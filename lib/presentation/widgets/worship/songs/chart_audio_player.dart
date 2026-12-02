import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';
import '../../../../domain/entities/worship_song_file.dart';
import 'chart_audio_card.dart';

/// Reference audio of the song: play / pause with a thin progress bar.
class ChartAudioPlayer extends StatefulWidget {
  final WorshipSongFile file;

  const ChartAudioPlayer({super.key, required this.file});

  @override
  State<ChartAudioPlayer> createState() => _ChartAudioPlayerState();
}

class _ChartAudioPlayerState extends State<ChartAudioPlayer> {
  VideoPlayerController? _controller;
  bool _initializing = false;
  bool _failed = false;

  @override
  void didUpdateWidget(ChartAudioPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.file.url != oldWidget.file.url) {
      _resetController();
    }
  }

  void _resetController() {
    _controller?.dispose();
    _controller = null;
    _initializing = false;
    _failed = false;
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (_initializing) return;
    var c = _controller;
    if (c == null) {
      final rawUrl = (widget.file.url ?? '').trim();
      final uri = rawUrl.isEmpty ? null : Uri.tryParse(rawUrl);
      if (uri == null || !uri.hasScheme) {
        if (mounted) setState(() => _failed = true);
        return;
      }
      setState(() {
        _initializing = true;
        _failed = false;
      });
      final next = VideoPlayerController.networkUrl(uri)
        ..addListener(() => mounted ? setState(() {}) : null);
      try {
        await next.initialize();
      } catch (_) {
        await next.dispose();
        if (mounted) {
          setState(() {
            _initializing = false;
            _failed = true;
          });
        }
        return;
      }
      if (!mounted || widget.file.url?.trim() != rawUrl) {
        await next.dispose();
        return;
      }
      c = _controller = next;
      setState(() => _initializing = false);
    }
    if (!c.value.isInitialized) return;
    c.value.isPlaying ? await c.pause() : await c.play();
  }

  @override
  Widget build(BuildContext context) {
    final v = _controller?.value;
    final total = v?.duration.inMilliseconds ?? 0;
    return ChartAudioCard(
      name: widget.file.name,
      playing: v?.isPlaying == true,
      failed: _failed,
      progress: total == 0 ? 0.0 : v!.position.inMilliseconds / total,
      duration: total > 0 ? v!.duration : null,
      onToggle: _initializing ? null : _toggle,
    );
  }
}
