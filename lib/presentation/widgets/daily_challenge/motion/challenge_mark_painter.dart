import 'package:material_ui/material_ui.dart';

/// A check or a cross drawn stroke by stroke, as if by hand. [progress] goes 0 → 1.
class ChallengeMarkPainter extends CustomPainter {
  final bool check;
  final double progress;
  final Color color;

  const ChallengeMarkPainter({required this.check, required this.progress, required this.color});

  Path _path(Size s) {
    final w = s.width, h = s.height;
    if (check) {
      return Path()
        ..moveTo(w * 0.27, h * 0.52)
        ..lineTo(w * 0.44, h * 0.68)
        ..lineTo(w * 0.74, h * 0.36);
    }
    return Path()
      ..moveTo(w * 0.32, h * 0.32)
      ..lineTo(w * 0.68, h * 0.68)
      ..moveTo(w * 0.68, h * 0.32)
      ..lineTo(w * 0.32, h * 0.68);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = size.shortestSide * 0.1
      ..color = color;

    // Every stroke draws in turn: the cross's second line starts when the first ends.
    final metrics = _path(size).computeMetrics().toList();
    final total = metrics.fold<double>(0, (sum, m) => sum + m.length);
    var left = total * progress.clamp(0.0, 1.0);
    for (final m in metrics) {
      if (left <= 0) break;
      canvas.drawPath(m.extractPath(0, left.clamp(0, m.length)), paint);
      left -= m.length;
    }
  }

  @override
  bool shouldRepaint(ChallengeMarkPainter old) => old.progress != progress || old.check != check || old.color != color;
}
