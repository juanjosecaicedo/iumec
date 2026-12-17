import 'package:material_ui/material_ui.dart';

/// What a group chat is about, in a rounded square; people use circles.
class ChatSubjectIcon extends StatelessWidget {
  final IconData icon;
  final double size;

  const ChatSubjectIcon(this.icon, {super.key, this.size = 44});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: cs.surfaceContainer,
        borderRadius: BorderRadius.circular(size * 0.27),
      ),
      child: Icon(icon, size: size * 0.5, color: cs.onSurface),
    );
  }
}
