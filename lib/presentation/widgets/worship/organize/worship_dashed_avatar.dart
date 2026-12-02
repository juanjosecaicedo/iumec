import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

/// The avatar of an empty slot: a circle drawn with a dashed line.
class WorshipDashedAvatar extends StatelessWidget {
  final double size;
  const WorshipDashedAvatar({super.key, this.size = 40});

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _DashedCirclePainter(Theme.of(context).colorScheme.outline),
  );
}

class _DashedCirclePainter extends CustomPainter {
  final Color color;
  const _DashedCirclePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 1.5;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    final radius = (size.width - stroke) / 2;
    const dashes = 18;
    const sweep = 2 * math.pi / dashes;
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: radius,
    );
    for (var i = 0; i < dashes; i++) {
      canvas.drawArc(rect, i * sweep, sweep * 0.55, false, paint);
    }
  }

  @override
  bool shouldRepaint(_DashedCirclePainter old) => old.color != color;
}
