import 'package:material_ui/material_ui.dart';

/// Play or pause, over the lesson's video.
class CourseLessonPlayButton extends StatelessWidget {
  final bool playing;
  final VoidCallback onPressed;

  const CourseLessonPlayButton({super.key, required this.playing, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return IconButton.filled(
      onPressed: onPressed,
      // The theme paints icon buttons in ink, which is lost on the green fill.
      style: IconButton.styleFrom(backgroundColor: cs.primaryContainer, foregroundColor: cs.primary),
      icon: Icon(playing ? Icons.pause : Icons.play_arrow, size: 30),
    );
  }
}
