import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

/// One piece of confetti, launched from the burst's centre.
class ConfettiPiece {
  final double angle;
  final double speed;
  final double spin;
  final double size;
  final Color color;

  const ConfettiPiece(this.angle, this.speed, this.spin, this.size, this.color);

  /// A fixed seed keeps every celebration looking the same.
  static List<ConfettiPiece> burst(List<Color> palette, {int count = 26}) {
    final random = math.Random(7);
    return List.generate(count, (i) {
      // Mostly upwards, spread across ±70°.
      final angle = -math.pi / 2 + (random.nextDouble() - 0.5) * math.pi * 0.78;
      return ConfettiPiece(
        angle,
        160 + random.nextDouble() * 140,
        (random.nextDouble() - 0.5) * 12,
        5 + random.nextDouble() * 5,
        palette[i % palette.length],
      );
    });
  }
}

/// Draws the pieces at [progress] (0 to 1): they fly out, fall and fade.
class ChallengeConfettiPainter extends CustomPainter {
  final List<ConfettiPiece> pieces;
  final double progress;

  const ChallengeConfettiPainter(this.pieces, this.progress);

  static const double _gravity = 520;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final origin = Offset(size.width / 2, size.height * 0.45);
    final t = progress * 1.4;
    final opacity = (1 - progress).clamp(0.0, 1.0);
    final paint = Paint();

    for (final p in pieces) {
      final dx = math.cos(p.angle) * p.speed * t;
      final dy = math.sin(p.angle) * p.speed * t + 0.5 * _gravity * t * t;
      paint.color = p.color.withValues(alpha: opacity);
      canvas
        ..save()
        ..translate(origin.dx + dx, origin.dy + dy)
        ..rotate(p.spin * t);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * 0.55),
          const Radius.circular(1.5),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(ChallengeConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
