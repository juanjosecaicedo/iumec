import 'package:material_ui/material_ui.dart';

/// The chat's icon in the menu: a rounded bubble with its tail at the bottom left.
class ChatGlyph extends StatelessWidget {
  final bool filled;
  final double? size;
  final Color? color;

  const ChatGlyph({super.key, this.filled = false, this.size, this.color});

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    return CustomPaint(
      size: Size.square(size ?? theme.size ?? 24),
      painter: _ChatGlyphPainter(color ?? theme.color ?? Theme.of(context).colorScheme.onSurface, filled),
    );
  }
}

class _ChatGlyphPainter extends CustomPainter {
  final Color color;
  final bool filled;
  const _ChatGlyphPainter(this.color, this.filled);

  static const _corner = Radius.circular(3.5);

  /// Drawn on a 24 by 24 grid.
  static final _bubble = Path()
    ..moveTo(7, 4)
    ..lineTo(17, 4)
    ..arcToPoint(const Offset(20.5, 7.5), radius: _corner)
    ..lineTo(20.5, 13.5)
    ..arcToPoint(const Offset(17, 17), radius: _corner)
    ..lineTo(13.5, 17)
    ..lineTo(8.5, 20.5)
    ..lineTo(8.5, 17)
    ..lineTo(7, 17)
    ..arcToPoint(const Offset(3.5, 13.5), radius: _corner)
    ..lineTo(3.5, 7.5)
    ..arcToPoint(const Offset(7, 4), radius: _corner)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.9
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(_bubble, paint);
    if (filled) canvas.drawPath(_bubble, paint..style = PaintingStyle.fill);
  }

  @override
  bool shouldRepaint(_ChatGlyphPainter old) => old.color != color || old.filled != filled;
}
