import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:video_player/video_player.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../../core/utils/media_cache_key.dart';
import '../../core/utils/daily_verse_formatters.dart';
import '../../core/utils/url_launcher_util.dart';
import '../../domain/entities/daily_verse.dart';
import '../providers/daily_verse_engagement_provider.dart';
import '../providers/daily_verse_provider.dart';
import '../widgets/daily_verse/engagement/comments_sheet.dart';
import '../widgets/daily_verse/engagement/story_engagement_factory.dart';
import '../widgets/daily_verse/engagement/story_engagement_bar.dart';
import '../widgets/daily_verse/engagement/story_share_count.dart';
import '../widgets/daily_verse/summary/summary_story_slide.dart';
import '../widgets/daily_verse/daily_verse_theme_helper.dart';
import '../widgets/daily_verse/daily_verse_video_player_factory.dart';
import '../widgets/daily_verse/story_frame/story_wide_frame.dart';

import '../../core/l10n/app_strings.dart';
typedef DailyVerseVideoControllerBuilder =
    Future<VideoPlayerController> Function(DailyVerse verse);

class DailyVerseStoryScreen extends StatefulWidget {
  final DailyVerseToday today;
  final int? memberId;
  final String? documentNumber;
  final int? churchId;
  final DailyVerseVideoControllerBuilder? videoControllerBuilder;
  final Future<void> Function(String text, {String? subject})? onShare;

  const DailyVerseStoryScreen({
    super.key,
    required this.today,
    this.memberId,
    this.documentNumber,
    this.churchId,
    this.videoControllerBuilder,
    this.onShare,
  });

  @override
  State<DailyVerseStoryScreen> createState() => _DailyVerseStoryScreenState();
}

class _DailyVerseStoryScreenState extends State<DailyVerseStoryScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _story1Controller;
  late final AnimationController _summaryController;
  late final String _sessionKey;
  DailyVerseEngagementProvider? _engagement;

  /// The home's verse provider, kept to hand it the story's counters on close.
  DailyVerseProvider? _homeVerse;

  DailyVerse get _verse => widget.today.verse!;
  bool get _hasSummary => _verse.hasSummary;
  int get _storyCount => 1 + (_verse.hasVideo ? 1 : 0) + (_hasSummary ? 1 : 0);
  int get _summaryIndex => _hasSummary ? _storyCount - 1 : -1;
  bool get _onVideo => _verse.hasVideo && _currentIndex == 1;
  bool get _onSummary => _hasSummary && _currentIndex == _summaryIndex;
  bool get _showEngagement => _engagement != null;
  double get _barInset => _showEngagement
      ? StoryEngagementBar.heightFor(reactions: _engagement!.config.reactionsEnabled)
      : 0;

  /// Timer of the current non-video story (verse or summary).
  AnimationController? get _activeTimer => _currentIndex == 0
      ? _story1Controller
      : (_onSummary ? _summaryController : null);

  int _currentIndex = 0;
  bool _isHoldingPause = false;
  double _dragOffsetY = 0;
  bool _closing = false;

  bool _story1Reported = false;
  bool _story2Reported = false;
  bool _story3Reported = false;
  int _maxVideoProgressPercent = 0;
  int _lastSentVideoProgressPercent = 0;

  VideoPlayerController? _videoController;
  bool _videoInitializing = false;
  String? _videoError;
  double _videoProgressFraction = 0.0;
  bool _videoCompletedHandled = false;
  bool _muted = false;
  bool _isDownloadingVideoForShare = false;

  @override
  void initState() {
    super.initState();
    _homeVerse = _safeProvider();
    WidgetsBinding.instance.addObserver(this);
    _enableWakelock();
    final durationSec = math.max(
      3,
      widget.today.appConfig.storyDurationSeconds,
    );
    _sessionKey =
        'dv_${_verse.id}_${_verse.sourceType}_${DateTime.now().microsecondsSinceEpoch}';

    _story1Controller =
        AnimationController(
          vsync: this,
          duration: Duration(seconds: durationSec),
        )..addStatusListener((status) {
          if (status == AnimationStatus.completed &&
              _currentIndex == 0 &&
              mounted &&
              !_closing) {
            if (_storyCount > 1) {
              _goToStory(1);
            } else {
              _closeStory();
            }
          }
        });

    _summaryController = AnimationController(
      vsync: this,
      duration: Duration(seconds: dailyVerseSummarySeconds(_verse.summaryHtml, durationSec)),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed && _onSummary && mounted && !_closing) {
          _closeStory();
        }
      });

    unawaited(_initEngagement());

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _reportStoryOpen(1);
      if (_verse.hasVideo && _verse.videoUrl != null) {
        unawaited(_initVideoIfNeeded());
      }
      _story1Controller.forward();
    });
  }

  Future<void> _initEngagement() async {
    final engagement = await createStoryEngagement(
      today: widget.today,
      dailyVerseProvider: _safeProvider(),
      memberId: widget.memberId,
      documentNumber: widget.documentNumber,
    );
    if (!mounted) {
      engagement?.dispose();
      return;
    }
    setState(() => _engagement = engagement);
  }

  Future<void> _openComments() async {
    final engagement = _engagement;
    if (engagement == null) return;
    _pauseForInteraction();
    await showDailyVerseComments(context, engagement);
    if (mounted) _resumeAfterInteraction();
  }

  void _onInteractionChanged(bool open) =>
      open ? _pauseForInteraction() : _resumeAfterInteraction();

  /// Pauses without the "hold" dimming (reaction picker, comments sheet).
  void _pauseForInteraction() {
    _activeTimer?.stop();
    if (_onVideo) _videoController?.pause();
  }

  void _resumeAfterInteraction() {
    if (_closing || _isHoldingPause) return;
    final timer = _activeTimer;
    final video = _videoController;
    if (timer != null) {
      timer.forward();
    } else if (video != null && video.value.isInitialized && !_videoCompletedHandled) {
      video.play();
    }
  }

  void _advanceOrClose() {
    if (_currentIndex < _storyCount - 1) {
      _goToStory(_currentIndex + 1);
    } else {
      _closeStory();
    }
  }

  DailyVerseProvider? _safeProvider() {
    try {
      return context.read<DailyVerseProvider>();
    } catch (_) {
      return null;
    }
  }

  void _reportStoryOpen(int storyIndex) {
    if (storyIndex == 1 && _story1Reported) return;
    if (storyIndex == 2 && _story2Reported) return;
    if (storyIndex == 3 && _story3Reported) return;
    if (storyIndex == 1) _story1Reported = true;
    if (storyIndex == 2) _story2Reported = true;
    if (storyIndex == 3) _story3Reported = true;

    _safeProvider()?.recordStoryOpen(
      verse: _verse,
      storyIndex: storyIndex,
      sessionKey: _sessionKey,
      memberId: widget.memberId,
      documentNumber: widget.documentNumber,
      churchId: widget.churchId,
    );
  }

  void _flushVideoProgress() {
    if (_maxVideoProgressPercent <= _lastSentVideoProgressPercent ||
        _maxVideoProgressPercent <= 0) {
      return;
    }
    _lastSentVideoProgressPercent = _maxVideoProgressPercent;
    _safeProvider()?.reportVideoProgress(
      verse: _verse,
      progressPercent: _maxVideoProgressPercent,
      memberId: widget.memberId,
      documentNumber: widget.documentNumber,
      churchId: widget.churchId,
    );
  }

  Future<void> _initVideoIfNeeded() async {
    if (!_verse.hasVideo || _verse.videoUrl == null) return;
    if (_videoController != null && _videoController!.value.isInitialized) {
      await _videoController!.seekTo(Duration.zero);
      if (mounted && _onVideo && !_isHoldingPause) {
        if (widget.today.appConfig.videoAutoplay) {
          await _videoController!.play();
        }
      }
      return;
    }

    if (_videoInitializing) return;

    setState(() {
      _videoInitializing = true;
      _videoError = null;
      _videoProgressFraction = 0.0;
      _videoCompletedHandled = false;
    });

    try {
      VideoPlayerController controller;
      String? localPath;
      if (widget.videoControllerBuilder != null) {
        controller = await widget.videoControllerBuilder!(_verse);
      } else {
        localPath = await _safeProvider()?.resolveVideoPath(
          _verse.videoUrl!,
        );
        controller = createDailyVerseVideoController(
          networkUrl: _verse.videoUrl!,
          cachedLocalPath: localPath,
        );
      }

      if (!mounted) {
        await controller.dispose();
        return;
      }

      try {
        await controller.initialize();
      } catch (initErr) {
        // If playing from local cache failed (e.g. incomplete or corrupt download),
        // purge corrupted cached file and fallback to direct streaming.
        if (localPath != null && widget.videoControllerBuilder == null) {
          try {
            final f = File(localPath);
            if (f.existsSync()) f.deleteSync();
          } catch (_) {}
          await controller.dispose();
          if (!mounted) return;
          controller = createDailyVerseVideoController(
            networkUrl: _verse.videoUrl!,
            cachedLocalPath: null,
          );
          await controller.initialize();
        } else {
          rethrow;
        }
      }

      await controller.setLooping(false);
      await controller.setVolume(_muted ? 0.0 : 1.0);
      controller.addListener(_onVideoTick);

      if (!mounted) {
        controller.removeListener(_onVideoTick);
        await controller.dispose();
        return;
      }

      setState(() {
        _videoController = controller;
        _videoInitializing = false;
      });

      if (_onVideo &&
          !_isHoldingPause &&
          widget.today.appConfig.videoAutoplay) {
        await controller.play();
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _videoInitializing = false;
        _videoError = context.tr(
          'No pudimos reproducir el video en este momento.',
        );
      });
    }
  }

  void _onVideoTick() {
    final controller = _videoController;
    if (controller == null || !controller.value.isInitialized || !mounted) {
      return;
    }
    final durationMs = controller.value.duration.inMilliseconds;
    if (durationMs <= 0) return;

    final positionMs = controller.value.position.inMilliseconds;
    final fraction = (positionMs / durationMs).clamp(0.0, 1.0);
    final percent = (fraction * 100).round().clamp(0, 100);

    if (percent > _maxVideoProgressPercent) {
      _maxVideoProgressPercent = percent;
    }

    if ((fraction - _videoProgressFraction).abs() >= 0.005 || fraction >= 1.0) {
      setState(() {
        _videoProgressFraction = fraction;
      });
    }

    if (positionMs >= durationMs - 150 &&
        !_videoCompletedHandled &&
        _onVideo &&
        !_isHoldingPause) {
      _videoCompletedHandled = true;
      _maxVideoProgressPercent = 100;
      _flushVideoProgress();
      _advanceOrClose();
    }
  }

  void _goToStory(int index) {
    if (index < 0 || index >= _storyCount || _closing) return;

    if (_onVideo) {
      _flushVideoProgress();
      _videoController?.pause();
    }
    _story1Controller.stop();
    _summaryController.stop();
    setState(() {
      _currentIndex = index;
    });

    if (index == 0) {
      _story1Controller.forward(from: 0.0);
    } else if (_onVideo) {
      _videoCompletedHandled = false;
      _reportStoryOpen(2);
      unawaited(_initVideoIfNeeded());
    } else if (_onSummary) {
      _reportStoryOpen(3);
      _summaryController.forward(from: 0.0);
    }
  }

  void _pauseCurrentStory() {
    if (_isHoldingPause || _closing) return;
    setState(() => _isHoldingPause = true);
    final timer = _activeTimer;
    if (timer != null) {
      timer.stop();
    } else {
      _videoController?.pause();
    }
  }

  void _resumeCurrentStory() {
    if (!_isHoldingPause || _closing) return;
    setState(() => _isHoldingPause = false);
    final timer = _activeTimer;
    if (timer != null) {
      timer.forward();
    } else if (_videoController != null &&
        _videoController!.value.isInitialized &&
        !_videoCompletedHandled) {
      _videoController!.play();
    }
  }

  void _toggleMute() {
    final nextMuted = !_muted;
    setState(() => _muted = nextMuted);
    _videoController?.setVolume(nextMuted ? 0.0 : 1.0);
  }

  void _toggleVideoPlayPause() {
    final controller = _videoController;
    if (controller == null || !controller.value.isInitialized) return;
    setState(() {
      if (controller.value.isPlaying) {
        controller.pause();
      } else {
        controller.play();
      }
    });
  }

  void _handleTapUp(TapUpDetails details, double width) {
    if (_closing || _dragOffsetY > 10) return;
    if (details.localPosition.dx < width * 0.30) {
      _goToPrevious();
    } else {
      _advanceOrClose();
    }
  }

  /// Previous story, or restarts the first one when already on it.
  void _goToPrevious() {
    if (_closing) return;
    if (_currentIndex > 0) {
      _goToStory(_currentIndex - 1);
    } else {
      _story1Controller.forward(from: 0.0);
    }
  }

  /// Blurred background behind the story card on tablets and computers.
  Widget _buildWideBackdrop() {
    final thumb = _verse.thumbnailUrl?.trim();
    if (_onVideo && thumb != null && thumb.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: thumb,
        cacheKey: stableMediaCacheKey(thumb),
        fit: BoxFit.cover,
        errorWidget: (_, _, _) => const ColoredBox(color: Colors.black),
      );
    }
    if (_onVideo) return const ColoredBox(color: Colors.black);
    return DecoratedBox(
      decoration: DailyVerseThemeHelper.buildBackgroundDecoration(_verse),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _enableWakelock();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      _disableWakelock();
    }
  }

  void _enableWakelock() {
    WakelockPlus.enable().catchError((_) {});
  }

  void _disableWakelock() {
    WakelockPlus.disable().catchError((_) {});
  }

  /// Adds one to the shares; the story may be closed before the answer.
  Future<void> _countShare() async {
    final total = await _homeVerse?.countShare(_verse);
    if (mounted && total != null) _engagement?.setShares(total);
  }

  void _countUnlessDismissed(ShareResult result) {
    if (result.status != ShareResultStatus.dismissed) unawaited(_countShare());
  }

  Future<void> _shareStory() async {
    if (_isDownloadingVideoForShare) return;
    _pauseCurrentStory();

    String shareText =
        '«${_verse.verseText.trim()}»\n\n— ${_verse.formattedReference} (${_verse.bibleVersion})';
    String shareSubject =
        '${_verse.formattedReference} - ${context.tr('Versículo del día')}';

    try {
      final buffer = StringBuffer();
      buffer.writeln('«${_verse.verseText.trim()}»');
      buffer.writeln();
      buffer.write('— ${_verse.formattedReference} (${_verse.bibleVersion})');

      if (_verse.memberName?.isNotEmpty == true) {
        buffer.writeln();
        buffer.write('${context.tr('Compartido por:')} ${_verse.memberName}');
        if (_verse.memberChurchName?.isNotEmpty == true) {
          buffer.write(' (${_verse.memberChurchName})');
        }
      }

      shareText = buffer.toString();
      shareSubject =
          '${_verse.formattedReference} - ${context.tr('Versículo del día')}';

      if (widget.onShare != null) {
        await widget.onShare!(shareText, subject: shareSubject);
        return;
      }

      if (kIsWeb) {
        await _showWebShareModal(shareText, shareSubject);
        return;
      }

      final videoUrl = _verse.videoUrl?.trim();
      final hasVideoUrl = videoUrl != null && videoUrl.isNotEmpty;

      File? videoFile;
      if (hasVideoUrl) {
        try {
          final fileInfo =
              await DefaultCacheManager().getFileFromCache(videoUrl);
          final isCached = fileInfo != null && fileInfo.file.existsSync();
          if (!isCached && mounted) {
            setState(() => _isDownloadingVideoForShare = true);
          }
          videoFile = await DefaultCacheManager().getSingleFile(videoUrl);
        } catch (downloadErr) {
          debugPrint(
            '[DailyVerseStoryScreen] Error retrieving video for share: $downloadErr',
          );
        } finally {
          if (mounted && _isDownloadingVideoForShare) {
            setState(() => _isDownloadingVideoForShare = false);
          }
        }
      }

      if (!mounted || _closing) return;

      final box = context.findRenderObject() as RenderBox?;
      final rect = box != null
          ? (box.localToGlobal(Offset.zero) & box.size)
          : null;

      if (videoFile != null && videoFile.existsSync()) {
        try {
          final result = await SharePlus.instance.share(
            ShareParams(
              files: [XFile(videoFile.path, mimeType: 'video/mp4')],
              text: shareText,
              subject: shareSubject,
              sharePositionOrigin: rect,
              mailToFallbackEnabled: false,
            ),
          );
          _countUnlessDismissed(result);
          return;
        } catch (shareFileErr) {
          debugPrint(
            '[DailyVerseStoryScreen] Error sharing video file, falling back to text: $shareFileErr',
          );
        }
      }

      final result = await SharePlus.instance.share(
        ShareParams(
          text: shareText,
          subject: shareSubject,
          sharePositionOrigin: rect,
          mailToFallbackEnabled: false,
        ),
      );
      _countUnlessDismissed(result);
    } catch (e) {
      debugPrint('[DailyVerseStoryScreen] Error sharing story: $e');
      if (mounted && !_closing) {
        await _showWebShareModal(shareText, shareSubject);
      }
    } finally {
      if (mounted) {
        if (_isDownloadingVideoForShare) {
          setState(() => _isDownloadingVideoForShare = false);
        }
        if (!_closing) {
          _resumeCurrentStory();
        }
      }
    }
  }

  Future<void> _showWebShareModal(String shareText, String shareSubject) async {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalContext) {
        return Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 480),
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.35),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: theme.primaryColor.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          LucideIcons.share2,
                          size: 20,
                          color: theme.primaryColor,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.tr('Compartir en redes sociales'),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                            ),
                            Text(
                              _verse.formattedReference,
                              style: TextStyle(
                                fontSize: 13,
                                color: isDark ? Colors.white70 : Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: context.tr('Cerrar'),
                        icon: Icon(
                          LucideIcons.x,
                          size: 20,
                          color: isDark ? Colors.white60 : Colors.black45,
                        ),
                        onPressed: () => Navigator.of(modalContext).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.black.withValues(alpha: 0.25)
                          : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.08)
                            : const Color(0xFFE2E8F0),
                      ),
                    ),
                    child: Text(
                      '«${_verse.verseText.trim()}»',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontStyle: FontStyle.italic,
                        fontSize: 13,
                        color: isDark
                            ? Colors.white70
                            : const Color(0xFF334155),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.spaceAround,
                    children: [
                      _buildShareActionItem(
                        modalContext: modalContext,
                        icon: LucideIcons.messageCircle,
                        iconColor: Colors.white,
                        bgColor: const Color(0xFF25D366),
                        label: 'WhatsApp',
                        onTap: () {
                          Navigator.of(modalContext).pop();
                          unawaited(_countShare());
                          openExternalUrl(
                            'https://api.whatsapp.com/send?text=${Uri.encodeComponent(shareText)}',
                          );
                        },
                      ),
                      _buildShareActionItem(
                        modalContext: modalContext,
                        icon: LucideIcons.copy,
                        iconColor: Colors.white,
                        bgColor: const Color(0xFF2563EB),
                        label: context.tr('Copiar texto'),
                        onTap: () async {
                          await Clipboard.setData(
                            ClipboardData(text: shareText),
                          );
                          unawaited(_countShare());
                          if (!modalContext.mounted) return;
                          Navigator.of(modalContext).pop();
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  context.tr('¡Copiado al portapapeles!'),
                                ),
                                duration: const Duration(seconds: 2),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          }
                        },
                      ),
                      if (_verse.videoUrl != null &&
                          _verse.videoUrl!.trim().isNotEmpty) ...[
                        _buildShareActionItem(
                          modalContext: modalContext,
                          icon: LucideIcons.download,
                          iconColor: Colors.white,
                          bgColor: const Color(0xFF0D9488),
                          label: context.tr('Descargar video'),
                          onTap: () {
                            Navigator.of(modalContext).pop();
                            openExternalUrl(_verse.videoUrl!.trim());
                          },
                        ),
                        _buildShareActionItem(
                          modalContext: modalContext,
                          icon: LucideIcons.link,
                          iconColor: Colors.white,
                          bgColor: const Color(0xFF4F46E5),
                          label: context.tr('Copiar enlace'),
                          onTap: () async {
                            await Clipboard.setData(
                              ClipboardData(text: _verse.videoUrl!.trim()),
                            );
                            unawaited(_countShare());
                            if (!modalContext.mounted) return;
                            Navigator.of(modalContext).pop();
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    context.tr('¡Enlace del video copiado!'),
                                  ),
                                  duration: const Duration(seconds: 2),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            }
                          },
                        ),
                      ],
                      _buildShareActionItem(
                        modalContext: modalContext,
                        icon: LucideIcons.share2,
                        iconColor: Colors.white,
                        bgColor: const Color(0xFF1877F2),
                        label: 'Facebook',
                        onTap: () {
                          Navigator.of(modalContext).pop();
                          final url = _verse.videoUrl ?? '';
                          unawaited(_countShare());
                          openExternalUrl(
                            'https://www.facebook.com/sharer/sharer.php?u=${Uri.encodeComponent(url)}&quote=${Uri.encodeComponent(shareText)}',
                          );
                        },
                      ),
                      _buildShareActionItem(
                        modalContext: modalContext,
                        icon: LucideIcons.send,
                        iconColor: Colors.white,
                        bgColor: const Color(0xFF229ED9),
                        label: 'Telegram',
                        onTap: () {
                          Navigator.of(modalContext).pop();
                          final url = _verse.videoUrl ?? '';
                          unawaited(_countShare());
                          openExternalUrl(
                            'https://t.me/share/url?url=${Uri.encodeComponent(url)}&text=${Uri.encodeComponent(shareText)}',
                          );
                        },
                      ),
                      _buildShareActionItem(
                        modalContext: modalContext,
                        icon: LucideIcons.atSign,
                        iconColor: Colors.white,
                        bgColor: Colors.black,
                        label: 'X (Twitter)',
                        onTap: () {
                          Navigator.of(modalContext).pop();
                          unawaited(_countShare());
                          openExternalUrl(
                            'https://twitter.com/intent/tweet?text=${Uri.encodeComponent(shareText)}',
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildShareActionItem({
    required BuildContext modalContext,
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required String label,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(modalContext).brightness == Brightness.dark;
    final Widget iconWidget = Icon(icon, color: iconColor, size: 20);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 78,
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: bgColor,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: bgColor.withValues(alpha: 0.35),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Center(child: iconWidget),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: isDark ? Colors.white70 : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _closeStory() {
    if (_closing) return;
    _closing = true;
    _disableWakelock();
    _story1Controller.stop();
    _flushVideoProgress();
    _videoController?.pause();
    if (mounted) {
      Navigator.of(context).maybePop();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _disableWakelock();
    _flushVideoProgress();
    _story1Controller.dispose();
    _summaryController.dispose();
    final engagement = _engagement;
    if (engagement != null) {
      // The home shows the latest counters without fetching the verse again.
      _homeVerse?.applyEngagement(engagement.summary);
    }
    engagement?.dispose();
    if (_videoController != null) {
      _videoController!.removeListener(_onVideoTick);
      _videoController!.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dragProgress = (_dragOffsetY / 300).clamp(0.0, 1.0);
    final scale = 1.0 - (dragProgress * 0.08);
    final bgOpacity = (1.0 - (dragProgress * 0.45)).clamp(0.3, 1.0);

    return Scaffold(
      backgroundColor: Colors.black.withValues(alpha: bgOpacity),
      body: StoryWideFrame(
        backdrop: _buildWideBackdrop(),
        canGoBack: _currentIndex > 0,
        onPrevious: _goToPrevious,
        onNext: () {
          if (!_closing) _advanceOrClose();
        },
        onClose: _closeStory,
        story: LayoutBuilder(builder: (context, constraints) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: (details) => _handleTapUp(details, constraints.maxWidth),
        onLongPressStart: (_) => _pauseCurrentStory(),
        onLongPressEnd: (_) => _resumeCurrentStory(),
        onLongPressCancel: _resumeCurrentStory,
        onVerticalDragStart: (_) {
          final timer = _activeTimer;
          if (timer != null) {
            timer.stop();
          } else {
            _videoController?.pause();
          }
        },
        onVerticalDragUpdate: (details) {
          if (details.delta.dy > 0 || _dragOffsetY > 0) {
            setState(() {
              _dragOffsetY = (_dragOffsetY + details.delta.dy).clamp(
                0.0,
                400.0,
              );
            });
          }
        },
        onVerticalDragEnd: (details) {
          final velocity = details.primaryVelocity ?? 0;
          if (_dragOffsetY > 110 || velocity > 450) {
            _closeStory();
          } else {
            setState(() => _dragOffsetY = 0);
            if (!_isHoldingPause) {
              final timer = _activeTimer;
              if (timer != null) {
                timer.forward();
              } else if (_videoController != null &&
                  _videoController!.value.isInitialized &&
                  widget.today.appConfig.videoAutoplay) {
                _videoController!.play();
              }
            }
          }
        },
        child: Transform.translate(
          offset: Offset(0, _dragOffsetY),
          child: Transform.scale(
            scale: scale,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(_dragOffsetY > 4 ? 22 : 0),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (_currentIndex == 0)
                    _buildVerseStorySlide()
                  else if (_onVideo)
                    _buildVideoStorySlide()
                  else
                    SummaryStorySlide(
                      verse: _verse,
                      bottomInset: _barInset,
                      dimmed: _isHoldingPause,
                    ),
                  _buildTopOverlay(),
                  if (_engagement != null)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: ChangeNotifierProvider.value(
                        value: _engagement!,
                        child: AnimatedOpacity(
                          duration: const Duration(milliseconds: 150),
                          opacity: _isHoldingPause ? 0 : 1,
                          child: StoryEngagementBar(
                            onOpenComments: _openComments,
                            onInteractionChanged: _onInteractionChanged,
                          ),
                        ),
                      ),
                    ),
                  if (_isDownloadingVideoForShare)
                    _buildDownloadingShareOverlay(),
                ],
              ),
            ),
          ),
        ),
      )),
      ),
    );
  }

  Widget _buildTopOverlay() {
    final textColor = !_onVideo
        ? DailyVerseThemeHelper.parseHexColor(
            _verse.themeTextColor,
            fallback: Colors.white,
          )
        : Colors.white;

    return SafeArea(
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 150),
        opacity: _isHoldingPause ? 0.25 : 1.0,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: List.generate(_storyCount, (idx) {
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: idx < _storyCount - 1 ? 6 : 0,
                      ),
                      child: _buildProgressSegment(idx, textColor),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  CircleAvatar(
                    radius: 17,
                    backgroundColor: textColor.withValues(alpha: 0.2),
                    child: Icon(
                      LucideIcons.bookOpen,
                      size: 16,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _verse.memberName?.isNotEmpty == true
                              ? _verse.memberName!
                              : context.tr('Versículo del día'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: textColor,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            shadows: const [
                              Shadow(color: Colors.black38, blurRadius: 4),
                            ],
                          ),
                        ),
                        Text(
                          _verse.memberChurchName?.isNotEmpty == true
                              ? '${_verse.memberChurchName!} · ${widget.today.date}'
                              : widget.today.date,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: textColor.withValues(alpha: 0.85),
                            fontSize: 11,
                            shadows: const [
                              Shadow(color: Colors.black38, blurRadius: 4),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_onVideo && _videoController != null)
                    Container(
                      width: 36,
                      height: 36,
                      margin: const EdgeInsets.only(left: 6),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.38),
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        tooltip: context.tr(
                          _muted ? 'Activar sonido' : 'Silenciar',
                        ),
                        onPressed: _toggleMute,
                        icon: Icon(
                          _muted ? LucideIcons.volumeX : LucideIcons.volume2,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  Container(
                    width: 36,
                    height: 36,
                    margin: const EdgeInsets.only(left: 6),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.38),
                      shape: BoxShape.circle,
                    ),
                    child: _isDownloadingVideoForShare
                        ? const Center(
                            child: SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            ),
                          )
                        : IconButton(
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            tooltip: context.tr('Compartir'),
                            onPressed: _shareStory,
                            icon: const Icon(
                              LucideIcons.share2,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                  ),
                  if (_engagement != null) StoryShareCount(engagement: _engagement!),
                  if (!StoryWideFrame.isWide(MediaQuery.sizeOf(context).width))
                  Container(
                    width: 36,
                    height: 36,
                    margin: const EdgeInsets.only(left: 6),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.38),
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      tooltip: context.tr('Cerrar'),
                      onPressed: _closeStory,
                      icon: const Icon(
                        LucideIcons.x,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressSegment(int idx, Color barColor) {
    if (idx < _currentIndex) {
      return _progressBarTrack(1.0, barColor);
    }
    if (idx > _currentIndex) {
      return _progressBarTrack(0.0, barColor);
    }
    if (idx == 0) {
      return AnimatedBuilder(
        animation: _story1Controller,
        builder: (_, _) => _progressBarTrack(_story1Controller.value, barColor),
      );
    }
    if (idx == _summaryIndex) {
      return AnimatedBuilder(
        animation: _summaryController,
        builder: (_, _) => _progressBarTrack(_summaryController.value, barColor),
      );
    }
    return _progressBarTrack(_videoProgressFraction, barColor);
  }

  Widget _progressBarTrack(double value, Color color) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: SizedBox(
        height: 3.5,
        child: LinearProgressIndicator(
          value: value.clamp(0.0, 1.0),
          backgroundColor: color.withValues(alpha: 0.28),
          valueColor: AlwaysStoppedAnimation<Color>(color),
        ),
      ),
    );
  }

  Widget _buildDownloadingShareOverlay() {
    return Positioned.fill(
      child: AbsorbPointer(
        child: Container(
          color: Colors.black.withValues(alpha: 0.55),
          alignment: Alignment.center,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 32),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.4),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 32,
                  height: 32,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  context.tr('Preparando video para compartir...'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.none,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  context.tr('Descargando archivo...'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.normal,
                    decoration: TextDecoration.none,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVerseStorySlide() {
    final textColor = DailyVerseThemeHelper.parseHexColor(
      _verse.themeTextColor,
      fallback: Colors.white,
    );
    final align = DailyVerseThemeHelper.resolveTextAlign(_verse.themeAlignment);
    final crossAlign = DailyVerseThemeHelper.resolveCrossAxisAlignment(
      _verse.themeAlignment,
    );
    final verseStyle = DailyVerseThemeHelper.resolveVerseTextStyle(
      fontKey: _verse.themeFont,
      color: textColor,
      fontSize: 24,
      fontWeight: FontWeight.w700,
      height: 1.45,
    );

    return Container(
      decoration: DailyVerseThemeHelper.buildBackgroundDecoration(_verse),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(28, 92, 28, 32 + _barInset),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: crossAlign,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: textColor.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            context.tr(
                              widget.today.isPlanB
                                  ? 'VERSÍCULO DESTACADO'
                                  : 'VERSÍCULO DEL DÍA',
                            ),
                            style: TextStyle(
                              color: textColor,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: Text(
                            '“${_verse.verseText}”',
                            textAlign: align,
                            style: verseStyle,
                          ),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: Text(
                            _verse.displayReference,
                            textAlign: align,
                            style: TextStyle(
                              color: textColor.withValues(alpha: 0.92),
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              AnimatedOpacity(
                duration: const Duration(milliseconds: 150),
                opacity: _isHoldingPause ? 0.0 : 0.85,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _verse.hasVideo
                          ? LucideIcons.play
                          : LucideIcons.arrowDown,
                      size: 14,
                      color: textColor,
                    ),
                    const SizedBox(width: 6),
                    // Flexible: the story card on tablets/PC is narrower than a phone.
                    Flexible(
                      child: Text(
                        context.tr(
                          _verse.hasVideo
                              ? 'Mantén presionado para pausar · Toca para ver video'
                              : _hasSummary
                                  ? 'Mantén presionado para pausar · Toca para leer la reflexión'
                                  : 'Mantén presionado para pausar · Desliza para cerrar',
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVideoStorySlide() {
    final controller = _videoController;

    return Container(
      color: Colors.black,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (_verse.thumbnailUrl != null &&
              _verse.thumbnailUrl!.trim().isNotEmpty &&
              (controller == null || !controller.value.isInitialized))
            CachedNetworkImage(
              imageUrl: _verse.thumbnailUrl!,
              cacheKey: stableMediaCacheKey(_verse.thumbnailUrl!),
              fit: BoxFit.cover,
              errorWidget: (_, _, _) => const SizedBox.shrink(),
            ),
          if (controller != null && controller.value.isInitialized)
            Center(
              child: AspectRatio(
                aspectRatio: controller.value.aspectRatio > 0
                    ? controller.value.aspectRatio
                    : 9 / 16,
                // On the web the video is an HTML platform view, which wins
                // plain taps in the gesture arena: ignore it so tapping left or
                // right of the video still changes the story.
                child: IgnorePointer(child: VideoPlayer(controller)),
              ),
            ),
          if (_videoInitializing)
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: Colors.white),
                  SizedBox(height: 12),
                  Text(
                    context.tr('Cargando video...'),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          if (_videoError != null)
            Center(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 28),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.78),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.2),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      LucideIcons.circleAlert,
                      color: Colors.white,
                      size: 32,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _videoError!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton.icon(
                      onPressed: () {
                        setState(() {
                          _videoController?.dispose();
                          _videoController = null;
                          _videoError = null;
                        });
                        _initVideoIfNeeded();
                      },
                      icon: const Icon(LucideIcons.refreshCw, size: 16),
                      label: Text(context.tr('Reintentar')),
                    ),
                  ],
                ),
              ),
            ),
          if (controller != null &&
              controller.value.isInitialized &&
              !controller.value.isPlaying &&
              !_isHoldingPause &&
              !_videoCompletedHandled)
            Center(
              child: GestureDetector(
                onTap: _toggleVideoPlayPause,
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.55),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Icon(
                    LucideIcons.play,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
              ),
            ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: IgnorePointer(
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 150),
                opacity: _isHoldingPause ? 0.15 : 1.0,
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Colors.black87],
                    ),
                  ),
                  padding: EdgeInsets.fromLTRB(20, 48, 20, 28 + _barInset),
                  child: SafeArea(
                    top: false,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _verse.displayReference,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
