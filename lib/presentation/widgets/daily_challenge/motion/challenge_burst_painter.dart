import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

/// The "impact" around an icon: a ring that expands and fades, short rays that
/// shoot outwards and small sparkles between them. [progress] goes 0 → 1.
class ChallengeBurstPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color sparkle;
  final int rays;

  const ChallengeBurstPainter({required this.progress, required this.color, required this.sparkle, this.rays = 8});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final center = size.center(Offset.zero);
    final base = size.shortestSide / 2;
    final e = Curves.easeOutCubic.transform(progress);
    final fade = 1 - progress;

    // Shock ring.
    canvas.drawCircle(
      center,
      base + base * 0.9 * e,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1 + 5 * fade
        ..color = color.withValues(alpha: 0.55 * fade),
    );

    final ray = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 4 * fade + 1
      ..color = color.withValues(alpha: fade);
    final dot = Paint()..color = sparkle.withValues(alpha: fade);

    for (var i = 0; i < rays; i++) {
      final angle = 2 * math.pi * i / rays - math.pi / 2;
      final direction = Offset(math.cos(angle), math.sin(angle));
      final start = base + 6 + base * 0.7 * e;
      final length = base * 0.32 * (1 - e) + 3;
      canvas.drawLine(center + direction * start, center + direction * (start + length), ray);

      // A sparkle halfway between two rays, a little further out.
      final half = angle + math.pi / rays;
      final at = center + Offset(math.cos(half), math.sin(half)) * (base + base * 0.95 * e);
      canvas.drawCircle(at, 3.2 * fade, dot);
    }
  }

  @override
  bool shouldRepaint(ChallengeBurstPainter old) => old.progress != progress || old.color != color;
}
