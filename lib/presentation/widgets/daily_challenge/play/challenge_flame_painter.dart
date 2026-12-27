import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

/// Two flames, one inside the other, leaning and stretching from the base as
/// [flicker] runs. Drawn on a 48 × 56 grid.
class ChallengeFlamePainter extends CustomPainter {
  final Animation<double> flicker;
  final Color outer;
  final Color inner;

  ChallengeFlamePainter(this.flicker, this.outer, this.inner) : super(repaint: flicker);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.height / 56);
    final sway = math.sin(flicker.value * 2 * math.pi);
    // It leans and stretches from its base.
    canvas.translate(24, 52);
    canvas.rotate(sway * 0.05);
    canvas.scale(1 - sway * 0.03, 1 + sway * 0.04);
    canvas.translate(-24, -52);
    canvas.drawPath(_outer, Paint()..color = outer);
    canvas.drawPath(_inner, Paint()..color = inner);
  }

  static final _outer = Path()
    ..moveTo(25, 2)
    ..cubicTo(28, 12, 42, 18, 42, 34)
    ..arcToPoint(const Offset(6, 34), radius: const Radius.circular(18))
    ..cubicTo(6, 25, 11, 21, 14, 15)
    ..cubicTo(15, 20, 17, 23, 20, 24)
    ..cubicTo(21, 16, 20, 9, 25, 2)
    ..close();

  static final _inner = Path()
    ..moveTo(25, 24)
    ..cubicTo(27, 30, 34, 33, 34, 41)
    ..arcToPoint(const Offset(14, 41), radius: const Radius.circular(10))
    ..cubicTo(14, 36, 17, 34, 18, 30)
    ..cubicTo(19, 32, 20, 34, 22, 34)
    ..cubicTo(23, 30, 23, 27, 25, 24)
    ..close();

  @override
  bool shouldRepaint(ChallengeFlamePainter old) => old.outer != outer || old.inner != inner;
}
