import 'package:material_ui/material_ui.dart';

/// The trail joining the levels, bottom to top: a soft white band with dots,
/// green up to the level to play ([walked] points from the bottom) and grey
/// after it. It runs past the first and last levels as if it went on.
class WsMapPathPainter extends CustomPainter {
  /// Centres of the levels, from the bottom one to the top one.
  final List<Offset> points;
  final int walked;
  final Color band;
  final Color walkedColor;
  final Color aheadColor;

  const WsMapPathPainter({required this.points, required this.walked, required this.band, required this.walkedColor, required this.aheadColor});

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;
    final all = [Offset(points.first.dx + 40, size.height), ...points, Offset(points.last.dx + 50, points.last.dy - 70)];
    canvas.drawPath(
      _curve(all),
      Paint()
        ..color = band
        ..style = PaintingStyle.stroke
        ..strokeWidth = 22
        ..strokeCap = StrokeCap.round,
    );
    // all[0] is the start below the first level; the walked part ends at level number [walked].
    final split = walked.clamp(0, points.length);
    _dots(canvas, _curve(all.sublist(0, split + 1)), walkedColor);
    _dots(canvas, _curve(all.sublist(split)), aheadColor);
  }

  /// A smooth line through [pts] (Catmull-Rom as cubic Béziers).
  static Path _curve(List<Offset> pts) {
    final path = Path();
    if (pts.isEmpty) return path;
    path.moveTo(pts.first.dx, pts.first.dy);
    for (var i = 0; i < pts.length - 1; i++) {
      final p0 = i == 0 ? pts[i] : pts[i - 1];
      final p1 = pts[i], p2 = pts[i + 1];
      final p3 = i + 2 < pts.length ? pts[i + 2] : p2;
      final c1 = p1 + (p2 - p0) / 6;
      final c2 = p2 - (p3 - p1) / 6;
      path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p2.dx, p2.dy);
    }
    return path;
  }

  static void _dots(Canvas canvas, Path path, Color color) {
    final paint = Paint()..color = color;
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d <= metric.length; d += 11) {
        final at = metric.getTangentForOffset(d)?.position;
        if (at != null) canvas.drawCircle(at, 2, paint);
      }
    }
  }

  @override
  bool shouldRepaint(WsMapPathPainter old) =>
      old.points != points || old.walked != walked || old.band != band || old.walkedColor != walkedColor || old.aheadColor != aheadColor;
}
