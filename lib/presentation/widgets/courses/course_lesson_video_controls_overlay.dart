import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

class CourseLessonVideoControlsOverlay extends StatelessWidget {
  final VideoPlayerController controller;
  final bool isFullscreen;
  final VoidCallback onTogglePlay;
  final VoidCallback onToggleFullscreen;

  const CourseLessonVideoControlsOverlay({
    super.key,
    required this.controller,
    required this.isFullscreen,
    required this.onTogglePlay,
    required this.onToggleFullscreen,
  });

  static const _speeds = [1.0, 1.25, 1.5, 2.0];

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return d.inHours > 0 ? '${d.inHours}:$m:$s' : '$m:$s';
  }

  Future<void> _seek(int sec) async {
    final pos = controller.value.position + Duration(seconds: sec);
    final dur = controller.value.duration;
    await controller.seekTo(pos < Duration.zero ? Duration.zero : (pos > dur ? dur : pos));
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<VideoPlayerValue>(
      valueListenable: controller,
      builder: (context, val, _) => Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.black38, Colors.transparent, Colors.black87],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: PopupMenuButton<double>(
                  initialValue: val.playbackSpeed,
                  onSelected: controller.setPlaybackSpeed,
                  itemBuilder: (_) => [for (final s in _speeds) PopupMenuItem(value: s, child: Text('${s}x'))],
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(8)),
                    child: Text('${val.playbackSpeed}x',
                        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(onPressed: () => _seek(-10), icon: const Icon(Icons.replay_10, color: Colors.white, size: 30)),
                const SizedBox(width: 12),
                IconButton.filled(onPressed: onTogglePlay, icon: Icon(val.isPlaying ? Icons.pause : Icons.play_arrow, size: 30)),
                const SizedBox(width: 12),
                IconButton(onPressed: () => _seek(10), icon: const Icon(Icons.forward_10, color: Colors.white, size: 30)),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 0, 6, 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  VideoProgressIndicator(controller, allowScrubbing: true, padding: const EdgeInsets.symmetric(vertical: 4)),
                  Row(
                    children: [
                      Text('${_fmt(val.position)} / ${_fmt(val.duration)}',
                          style: const TextStyle(color: Colors.white, fontSize: 11.5)),
                      const Spacer(),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: onToggleFullscreen,
                        icon: Icon(isFullscreen ? Icons.fullscreen_exit : Icons.fullscreen, color: Colors.white),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
