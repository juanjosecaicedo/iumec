import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

/// Soft sunbeams turning slowly behind something that just went up. They fade
/// outwards by stacking three lengths of the same beam (no gradients: the
/// design system keeps surfaces flat).
class ChallengeRaysPainter extends CustomPainter {
  final double turn;
  final double opacity;
  final Color color;
  final int beams;

  const ChallengeRaysPainter({required this.turn, required this.opacity, required this.color, this.beams = 12});

  @override
  void paint(Canvas canvas, Size size) {
    if (opacity <= 0) return;
    final center = size.center(Offset.zero);
    final paint = Paint()..color = color.withValues(alpha: 0.09 * opacity);
    final half = math.pi / beams / 2;

    for (final reach in const [0.75, 0.55, 0.38]) {
      final radius = size.longestSide * reach;
      for (var i = 0; i < beams; i++) {
        final angle = turn + 2 * math.pi * i / beams;
        canvas.drawPath(
          Path()
            ..moveTo(center.dx, center.dy)
            ..lineTo(center.dx + math.cos(angle - half) * radius, center.dy + math.sin(angle - half) * radius)
            ..lineTo(center.dx + math.cos(angle + half) * radius, center.dy + math.sin(angle + half) * radius)
            ..close(),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(ChallengeRaysPainter old) => old.turn != turn || old.opacity != opacity || old.color != color;
}
