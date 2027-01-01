import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/daily_verse.dart';
import '../../domain/entities/daily_verse_engagement.dart';
import '../../domain/entities/daily_verse_freshness.dart';
import '../../domain/entities/daily_verse_live_event.dart';
import '../../domain/usecases/cache_daily_verse_engagement_usecase.dart';
import '../../domain/usecases/get_cached_daily_verse_video_usecase.dart';
import '../../domain/usecases/get_daily_verse_engagement_usecase.dart';
import '../../domain/usecases/get_today_daily_verse_usecase.dart';
import '../../domain/usecases/record_daily_verse_view_usecase.dart';
import '../../domain/usecases/share_daily_verse_usecase.dart';

@lazySingleton
class DailyVerseProvider extends ChangeNotifier {
  final GetTodayDailyVerseUseCase _getTodayDailyVerse;
  final RecordDailyVerseViewUseCase _recordDailyVerseView;
  final GetCachedDailyVerseVideoUseCase _getCachedDailyVerseVideo;
  final CacheDailyVerseEngagementUseCase _cacheEngagement;
  final GetDailyVerseEngagementUseCase _getEngagement;
  final ShareDailyVerseUseCase _share;

  DailyVerseProvider(
    this._getTodayDailyVerse,
    this._recordDailyVerseView,
    this._getCachedDailyVerseVideo,
    this._cacheEngagement,
    this._getEngagement,
    this._share,
  );

  static const _viewerIdPrefKey = 'daily_verse_viewer_id';

  DailyVerseToday? _today;
  bool _loading = false;
  String? _error;
  String? _viewerIdentifier;
  String? _lastContextSignature;
  GetTodayDailyVerseParams _lastParams = const GetTodayDailyVerseParams();
  Future<void>? _pending;


  DailyVerseToday? get today => _today;
  bool get loading => _loading;
  String? get error => _error;
  bool get isOptedOut => _today?.isOptedOut ?? false;
  DailyVerse? get verse => _today?.verse;


  /// Stable anonymous id of this device (shared by views, reactions and comments).
  Future<String> resolveViewerIdentifier() => _resolveViewerIdentifier();

  Future<String> _resolveViewerIdentifier() async {
    if (_viewerIdentifier != null) return _viewerIdentifier!;
    try {
      final prefs = await SharedPreferences.getInstance();
      final existing = prefs.getString(_viewerIdPrefKey);
      if (existing != null && existing.trim().isNotEmpty) {
        _viewerIdentifier = existing;
        return existing;
      }
      final rng = Random.secure();
      final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
      final generated = bytes
          .map((b) => b.toRadixString(16).padLeft(2, '0'))
          .join();
      await prefs.setString(_viewerIdPrefKey, generated);
      _viewerIdentifier = generated;
      return generated;
    } catch (_) {
      _viewerIdentifier = 'app_${DateTime.now().microsecondsSinceEpoch}';
      return _viewerIdentifier!;
    }
  }

  Future<void> loadToday({
    int? churchId,
    int? memberId,
    String? documentNumber,
    bool forceRefresh = false,
    bool silent = false,
  }) {
    // Callers that arrive while a request is running wait for it instead of
    // returning early, so a push never opens the verse that was in memory.
    final pending = _pending;
    if (pending != null) return pending;

    final signature = '$churchId|$memberId|$documentNumber';
    // The verse in memory is reused while it is fresh (same day, links not
    // about to expire...); otherwise the repository decides whether its
    // stored copy is enough or the server must be asked.
    final current = _today;
    if (!forceRefresh &&
        current != null &&
        _error == null &&
        _lastContextSignature == signature &&
        current.isFreshAt(DateTime.now())) {
      return Future<void>.value();
    }

    _lastContextSignature = signature;
    final request = _fetchToday(
      churchId: churchId,
      memberId: memberId,
      documentNumber: documentNumber,
      forceRefresh: forceRefresh,
      // A silent refresh (push, app resume) or a renewal of a verse that is
      // no longer fresh keeps the current one on screen and only replaces it
      // once the new one arrives.
      quiet: (silent || !forceRefresh) && _today != null,
    );
    _pending = request;
    return request.whenComplete(() => _pending = null);
  }

  Future<void> _fetchToday({
    int? churchId,
    int? memberId,
    String? documentNumber,
    required bool forceRefresh,
    required bool quiet,
  }) async {
    if (!quiet) {
      _loading = true;
      _error = null;
      notifyListeners();
    }

    try {
      _lastParams = GetTodayDailyVerseParams(
        churchId: churchId,
        memberId: memberId,
        documentNumber: documentNumber,
      );
      _today = await _getTodayDailyVerse(
        GetTodayDailyVerseParams(
          churchId: churchId,
          memberId: memberId,
          documentNumber: documentNumber,
          forceRefresh: forceRefresh,
        ),
      );
      _error = null;
      final videoUrl = _today?.verse?.videoUrl;
      if ((_today?.verse?.hasVideo ?? false) &&
          videoUrl != null &&
          videoUrl.trim().isNotEmpty) {
        prefetchVideo(videoUrl);
      }
    } on Failure catch (f) {
      if (!quiet) _error = f.message;
    } catch (_) {
      if (!quiet) _error = 'No pudimos cargar el versículo del día.';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Counters the viewer just saw in the story (their reaction, new
  /// comments): shown on the home and stored with the cached verse, instead
  /// of asking the server for the whole verse again when the story closes.
  void applyEngagement(DailyVerseEngagementSummary engagement) {
    final current = _today;
    if (current == null) return;
    _today = current.copyWith(engagement: engagement);
    // May run while the story route is being removed: notify afterwards.
    scheduleMicrotask(notifyListeners);
    unawaited(
      _cacheEngagement(_lastParams, engagement).catchError((_) {}),
    );
  }

  /// Someone reacted, commented or shared.
  void applyLive(DailyVerseTotalsChanged event) {
    final current = _today;
    if (current == null || !_isShown(event.verseId)) return;
    applyEngagement((current.engagement ?? const DailyVerseEngagementSummary()).withTotals(event.totals));
  }

  /// Reads the totals again, after some time without hearing the changes.
  Future<void> refreshEngagement() async {
    final verse = _today?.verse;
    if (verse == null || verse.isFallback) return;
    try {
      final summary = await _getEngagement(verse.id, await _viewer());
      if (_isShown(verse.id)) applyEngagement(summary);
    } catch (_) {
      // Counts are decorative: keep the last known values on failure.
    }
  }

  /// Counts a share of [verse]. Returns how many it has now, or null when it
  /// could not be counted, which is not worth an error message.
  Future<int?> countShare(DailyVerse verse) async {
    if (verse.isFallback) return null;
    try {
      final summary = await _share(verse.id, await _viewer());
      if (_isShown(verse.id)) applyEngagement(summary);
      return summary.sharesCount;
    } catch (_) {
      return null;
    }
  }

  /// Fallback verses have ids of their own, so they may repeat [verseId].
  bool _isShown(int verseId) {
    final verse = _today?.verse;
    return verse != null && !verse.isFallback && verse.id == verseId;
  }

  Future<DailyVerseViewer> _viewer() async {
    final viewer = DailyVerseViewer(memberId: _lastParams.memberId, documentNumber: _lastParams.documentNumber);
    return viewer.isMember ? viewer : DailyVerseViewer(viewerIdentifier: await _resolveViewerIdentifier());
  }

  Future<String?> resolveVideoPath(String videoUrl) {
    return _getCachedDailyVerseVideo(videoUrl);
  }

  void prefetchVideo(String videoUrl) {
    if (videoUrl.trim().isEmpty) return;
    unawaited(
      _getCachedDailyVerseVideo(videoUrl, prefetchOnly: true).catchError((_) => null),
    );
  }

  void recordStoryOpen({
    required DailyVerse verse,
    required int storyIndex,
    required String sessionKey,
    int? memberId,
    String? documentNumber,
    int? churchId,
  }) {
    final metricsEnabled = _today?.appConfig.metricsEnabled ?? true;
    if (!metricsEnabled || verse.id <= 0) return;

    unawaited(
      _dispatchView(
        verse: verse,
        storyIndex: storyIndex,
        videoProgressPercent: 0,
        idempotencyKey: '${sessionKey}_s$storyIndex',
        memberId: memberId,
        documentNumber: documentNumber,
        churchId: churchId,
      ),
    );
  }

  void reportVideoProgress({
    required DailyVerse verse,
    required int progressPercent,
    int? memberId,
    String? documentNumber,
    int? churchId,
  }) {
    final metricsEnabled = _today?.appConfig.metricsEnabled ?? true;
    final clamped = progressPercent.clamp(0, 100);
    if (!metricsEnabled || verse.id <= 0 || clamped <= 0) return;

    unawaited(
      _dispatchView(
        verse: verse,
        storyIndex: 2,
        videoProgressPercent: clamped,
        idempotencyKey: null,
        memberId: memberId,
        documentNumber: documentNumber,
        churchId: churchId,
      ),
    );
  }

  Future<void> _dispatchView({
    required DailyVerse verse,
    required int storyIndex,
    required int videoProgressPercent,
    required String? idempotencyKey,
    int? memberId,
    String? documentNumber,
    int? churchId,
  }) async {
    try {
      final viewerId = memberId == null && (documentNumber == null || documentNumber.isEmpty)
          ? await _resolveViewerIdentifier()
          : null;

      await _recordDailyVerseView(
        RecordDailyVerseViewParams(
          verseId: verse.id,
          storyIndex: storyIndex,
          sourceType: verse.sourceType,
          memberId: memberId,
          documentNumber: documentNumber,
          churchId: churchId,
          viewerIdentifier: viewerId,
          videoProgressPercent: videoProgressPercent,
          idempotencyKey: idempotencyKey,
        ),
      );
    } catch (_) {
      // Non-blocking analytics: swallow network/server errors quietly
    }
  }
}
