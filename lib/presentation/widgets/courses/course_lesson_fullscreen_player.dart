import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';
import 'course_lesson_video_controls_overlay.dart';

class CourseLessonFullscreenPlayer extends StatefulWidget {
  final VideoPlayerController controller;
  final VoidCallback onTogglePlay;

  const CourseLessonFullscreenPlayer({
    super.key,
    required this.controller,
    required this.onTogglePlay,
  });

  @override
  State<CourseLessonFullscreenPlayer> createState() =>
      _CourseLessonFullscreenPlayerState();
}

class _CourseLessonFullscreenPlayerState
    extends State<CourseLessonFullscreenPlayer> {
  bool _showControls = true;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
      DeviceOrientation.portraitUp,
    ]);
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ratio = widget.controller.value.aspectRatio > 0
        ? widget.controller.value.aspectRatio
        : 16 / 9;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => setState(() => _showControls = !_showControls),
          child: Center(
            child: AspectRatio(
              aspectRatio: ratio,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  VideoPlayer(widget.controller),
                  if (_showControls)
                    CourseLessonVideoControlsOverlay(
                      controller: widget.controller,
                      isFullscreen: true,
                      onTogglePlay: widget.onTogglePlay,
                      onToggleFullscreen: () => Navigator.of(context).pop(),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
