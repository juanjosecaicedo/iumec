import 'package:material_ui/material_ui.dart';
import '../../../../../core/l10n/app_strings.dart';

/// One emoji of the grid. Emojis with skin tones show a small corner mark and
/// open the tones with a long press (or a right click with the mouse).
class ChatEmojiCell extends StatelessWidget {
  final String char;
  final String name;
  final bool hasTones;
  final VoidCallback onTap;
  final VoidCallback onTones;

  const ChatEmojiCell({
    super.key,
    required this.char,
    required this.name,
    required this.hasTones,
    required this.onTap,
    required this.onTones,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Tooltip(
      message: name,
      waitDuration: const Duration(milliseconds: 600),
      child: Semantics(
        button: true,
        label: name,
        hint: hasTones ? context.tr('Mantén pulsado para cambiar el tono') : null,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          onLongPress: hasTones ? onTones : null,
          onSecondaryTap: hasTones ? onTones : null,
          child: Stack(
            alignment: Alignment.center,
            children: [
              ExcludeSemantics(
                child: Text(char, style: const TextStyle(fontSize: 28, height: 1.1)),
              ),
              if (hasTones)
                Positioned(
                  right: 4,
                  bottom: 4,
                  child: CustomPaint(
                    size: const Size(5, 5),
                    painter: _CornerMark(cs.outline),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CornerMark extends CustomPainter {
  final Color color;
  const _CornerMark(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_CornerMark old) => old.color != color;
}
