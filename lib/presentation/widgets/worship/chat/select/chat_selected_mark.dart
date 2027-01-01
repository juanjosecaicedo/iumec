import 'package:material_ui/material_ui.dart';

/// The check over a picked chat's picture, as in WhatsApp.
class ChatSelectedMark extends StatelessWidget {
  final bool selected;
  final Widget child;

  const ChatSelectedMark({super.key, required this.selected, required this.child});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        Positioned(
          right: -2,
          bottom: -2,
          child: AnimatedScale(
            scale: selected ? 1 : 0,
            duration: const Duration(milliseconds: 150),
            child: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: cs.primary,
                shape: BoxShape.circle,
                border: Border.all(color: cs.surface, width: 2),
              ),
              child: Icon(Icons.check, size: 12, color: cs.onPrimary),
            ),
          ),
        ),
      ],
    );
  }
}
