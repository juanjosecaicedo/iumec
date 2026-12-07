import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

/// A dashed circle drawn behind a child: marks a day a freeze covered.
class ChallengeDashedRing extends StatelessWidget {
  final Color color;
  final Widget? child;

  const ChallengeDashedRing({super.key, required this.color, this.child});

  @override
  Widget build(BuildContext context) => CustomPaint(painter: _DashedRingPainter(color), child: child);
}

class _DashedRingPainter extends CustomPainter {
  final Color color;

  const _DashedRingPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    const dashes = 16;
    const sweep = math.pi / dashes;
    final rect = Rect.fromLTWH(0.5, 0.5, size.width - 1, size.height - 1);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var i = 0; i < dashes; i++) {
      canvas.drawArc(rect, i * 2 * sweep, sweep, false, paint);
    }
  }

  @override
  bool shouldRepaint(_DashedRingPainter old) => old.color != color;
}
