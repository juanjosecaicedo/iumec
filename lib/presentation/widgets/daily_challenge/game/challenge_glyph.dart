import 'package:material_ui/material_ui.dart';
import 'challenge_glyph_paths.dart';

/// The game's own icons (flame, shield, medal, gift, flag), painted from the
/// design's SVG paths. They don't use the icon font: icons that only the
/// game screens use came out empty on devices.
enum ChallengeGlyphKind { flame, shield, medal, gift, flag }

class ChallengeGlyph extends StatelessWidget {
  final ChallengeGlyphKind kind;
  final double size;
  final Color color;

  const ChallengeGlyph(this.kind, {super.key, required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _GlyphPainter(kind, color)),
    );
  }
}

class _GlyphPainter extends CustomPainter {
  final ChallengeGlyphKind kind;
  final Color color;

  const _GlyphPainter(this.kind, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    canvas.scale(s);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(ChallengeGlyphPaths.of(kind), paint);
  }

  @override
  bool shouldRepaint(_GlyphPainter old) => old.kind != kind || old.color != color;
}
