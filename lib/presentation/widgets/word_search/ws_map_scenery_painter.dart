import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';

/// The landscape behind the level map, drawn from a 390-wide design: sky,
/// clouds and sparkles repeated every 560 px going up, and two hills with
/// trees along the bottom. Stretches to any width.
class WsMapSceneryPainter extends CustomPainter {
  final MapSceneColors scene;

  const WsMapSceneryPainter(this.scene);

  static const _tile = 560.0;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = scene.sky);
    final sx = size.width / 390;
    final cloud = Paint()..color = scene.cloud;
    final sparkle = Paint()..color = LuminaFaithDesignSystem.starYellow.withValues(alpha: 0.6);

    for (var top = 0.0; top < size.height - 120; top += _tile) {
      for (final (x, y, w) in const [(296.0, 126.0, 74.0), (22.0, 284.0, 72.0), (300.0, 396.0, 56.0)]) {
        if (top + y < size.height - 140) _cloud(canvas, Offset(x * sx, top + y), w, cloud);
      }
      for (final (x, y, r) in const [(356.0, 232.0, 7.0), (40.0, 220.0, 5.5), (362.0, 352.0, 4.5), (126.0, 388.0, 4.5)]) {
        if (top + y < size.height - 140) _sparkle(canvas, Offset(x * sx, top + y), r, sparkle);
      }
    }

    final base = size.height - 90;
    Offset p(double x, double y) => Offset(x * sx, base + y - 470);
    _hill(canvas, size, [p(0, 478), p(70, 444), p(140, 452), p(210, 476), p(330, 478), p(390, 450)], scene.hill);
    _hill(canvas, size, [p(0, 512), p(90, 482), p(170, 494), p(250, 512), p(350, 520), p(390, 500)], scene.hillDeep);
    for (final (x, y, r) in const [(318.0, 458.0, 14.0), (342.0, 466.0, 10.0), (200.0, 500.0, 11.0)]) {
      final c = p(x, y);
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(c.dx - 2, c.dy + r * 0.7, 4, r), const Radius.circular(2)),
        Paint()..color = scene.trunk,
      );
      canvas.drawCircle(c, r, Paint()..color = scene.tree);
    }
  }

  void _cloud(Canvas canvas, Offset at, double w, Paint paint) {
    final h = w * 0.38;
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(at.dx, at.dy + h * 0.45, w, h * 0.55), Radius.circular(h)), paint);
    canvas.drawCircle(Offset(at.dx + w * 0.38, at.dy + h * 0.5), h * 0.5, paint);
    canvas.drawCircle(Offset(at.dx + w * 0.64, at.dy + h * 0.6), h * 0.38, paint);
  }

  void _sparkle(Canvas canvas, Offset c, double r, Paint paint) {
    final s = r * 0.32;
    canvas.drawPath(
      Path()
        ..moveTo(c.dx, c.dy - r)
        ..lineTo(c.dx + s, c.dy - s)
        ..lineTo(c.dx + r, c.dy)
        ..lineTo(c.dx + s, c.dy + s)
        ..lineTo(c.dx, c.dy + r)
        ..lineTo(c.dx - s, c.dy + s)
        ..lineTo(c.dx - r, c.dy)
        ..lineTo(c.dx - s, c.dy - s)
        ..close(),
      paint,
    );
  }

  /// A hill through [pts] (left to right), filled down to the bottom.
  void _hill(Canvas canvas, Size size, List<Offset> pts, Color color) {
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 1; i < pts.length; i++) {
      final a = pts[i - 1], b = pts[i];
      final mid = (b.dx - a.dx) / 2;
      path.cubicTo(a.dx + mid, a.dy, b.dx - mid, b.dy, b.dx, b.dy);
    }
    path
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(WsMapSceneryPainter old) => old.scene != scene;
}
