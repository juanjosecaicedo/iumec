import 'package:material_ui/material_ui.dart';

/// The medal drawn for badges. Painted instead of taken from the icon font,
/// because `Icons.military_tech_*` shows up empty on devices.
class ChallengeMedalIcon extends StatelessWidget {
  final double size;
  final Color color;

  const ChallengeMedalIcon({super.key, required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _MedalPainter(color)),
    );
  }
}

class _MedalPainter extends CustomPainter {
  final Color color;

  const _MedalPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    // Drawn on a 24×24 grid, like the design's SVG.
    final s = size.width / 24;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8 * s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawCircle(Offset(12 * s, 9 * s), 6 * s, paint);
    final ribbon = Path()
      ..moveTo(8.5 * s, 14 * s)
      ..lineTo(7 * s, 22 * s)
      ..lineTo(12 * s, 19 * s)
      ..lineTo(17 * s, 22 * s)
      ..lineTo(15.5 * s, 14 * s);
    canvas.drawPath(ribbon, paint);
  }

  @override
  bool shouldRepaint(_MedalPainter old) => old.color != color;
}
