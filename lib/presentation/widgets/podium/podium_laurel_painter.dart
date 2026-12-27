import 'package:material_ui/material_ui.dart';
import 'podium_laurel_shapes.dart';

/// Paints two laurel branches around the avatar and, in the opening at the
/// top, as many stars as the place deserves (3, 2 or 1). The leaves grow from
/// the bottom up as [progress] runs and then the stars pop in.
class PodiumLaurelPainter extends CustomPainter {
  /// Length of the whole entrance; the times below are seconds inside it.
  static const Duration duration = Duration(milliseconds: 2200);

  final int rank;
  final Color color;
  final Color leafColor;
  final Animation<double> progress;
  final bool stars;

  PodiumLaurelPainter({required this.rank, required this.color, required this.leafColor, required this.progress, this.stars = true})
      : super(repaint: progress);

  /// Third place first, then the second and the first at the end.
  double get _start => switch (rank) { 1 => .5, 2 => .25, _ => 0 };

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(size.shortestSide / 100);
    _branch(canvas);
    canvas.save();
    canvas.scale(-1, 1);
    _branch(canvas);
    canvas.restore();
    if (stars) _stars(canvas);
    canvas.restore();
  }

  /// The branch on the right; the left one is its mirror image.
  void _branch(Canvas canvas) {
    final grown = _ramp(_start, .7);
    if (grown > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: PodiumLaurelShapes.stem),
        PodiumLaurelShapes.radians(PodiumLaurelShapes.from),
        PodiumLaurelShapes.radians(PodiumLaurelShapes.to - PodiumLaurelShapes.from) * grown,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 1.4
          ..color = color,
      );
    }
    for (var i = 0; i < PodiumLaurelShapes.pairs; i++) {
      final angle = 74 - i * 116 / (PodiumLaurelShapes.pairs - 1);
      final size = 1 - .035 * i;
      final pop = _pop(_start + i * .07, 1.12);
      _leaf(canvas, angle, 36, 14.5 * size, 6.4 * size, color, pop);
      _leaf(canvas, angle, -32, 11 * size, 5 * size, leafColor, pop);
    }
    _leaf(canvas, PodiumLaurelShapes.to, 0, 10, 4.4, color, _pop(_start + .56, 1.12));
  }

  void _leaf(Canvas canvas, double angle, double tilt, double length, double width, Color paint, double scale) {
    if (scale <= 0) return;
    final at = PodiumLaurelShapes.polar(PodiumLaurelShapes.stem, angle);
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.rotate(PodiumLaurelShapes.radians(angle - 90 + tilt));
    canvas.scale(scale);
    canvas.drawPath(PodiumLaurelShapes.leaf(length, width), Paint()..color = paint);
    canvas.restore();
  }

  void _stars(Canvas canvas) {
    for (final (i, angle) in PodiumLaurelShapes.starAngles(rank).indexed) {
      final start = _start + .75 + i * .12;
      final scale = _pop(start, 1.35);
      if (scale <= 0) continue;
      final at = PodiumLaurelShapes.polar(42.5, angle - 90);
      canvas.save();
      canvas.translate(at.dx, at.dy);
      canvas.rotate(PodiumLaurelShapes.radians(angle * .6 - 40 * (1 - _ramp(start, .45))));
      canvas.scale(scale);
      canvas.drawPath(PodiumLaurelShapes.star(angle == 0 ? 7.4 : 5.2), Paint()..color = color);
      canvas.restore();
    }
  }

  /// 0 → 1 with ease-out, from second [start] and during [length] seconds.
  double _ramp(double start, double length) {
    final seconds = progress.value * duration.inMilliseconds / 1000;
    return Curves.easeOut.transform(((seconds - start) / length).clamp(0.0, 1.0));
  }

  /// Grows a little past its size ([peak]) and settles on it.
  double _pop(double start, double peak) => _ramp(start, .45) * peak - _ramp(start + .45, .2) * (peak - 1);

  @override
  bool shouldRepaint(PodiumLaurelPainter old) => old.rank != rank || old.color != color || old.leafColor != leafColor || old.progress != progress;
}
