import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

/// One piece of confetti: where it starts, how it sways and spins, its shape.
class ConfettiPiece {
  final double x;
  final double offset;
  final double sway;
  final double spin;
  final double size;
  final bool round;
  final int color;

  const ConfettiPiece(this.x, this.offset, this.sway, this.spin, this.size, this.round, this.color);

  /// [count] pieces from a fixed seed, so every burst looks the same.
  static List<ConfettiPiece> generate(int count, int colors, {int seed = 7}) {
    final r = math.Random(seed);
    return List.generate(count, (i) => ConfettiPiece(
          r.nextDouble(),
          r.nextDouble(),
          1 + r.nextDouble() * 2,
          (r.nextBool() ? 1 : -1) * (2 + r.nextDouble() * 4),
          6 + r.nextDouble() * 5,
          i % 3 == 0,
          i % colors,
        ));
  }
}

/// Paints the pieces falling from the top edge to the bottom, swaying and
/// spinning, driven by [progress] (0–1, repeating).
class ConfettiPainter extends CustomPainter {
  final Animation<double> progress;
  final List<ConfettiPiece> pieces;
  final List<Color> colors;

  ConfettiPainter({required this.progress, required this.pieces, required this.colors})
      : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (final p in pieces) {
      final phase = (progress.value + p.offset) % 1.0;
      final y = -20 + phase * (size.height + 40);
      final x = p.x * size.width + math.sin(phase * math.pi * 2 * p.sway) * 14;
      paint.color = colors[p.color].withValues(alpha: phase > 0.85 ? (1 - phase) / 0.15 : 1);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(phase * p.spin * math.pi);
      if (p.round) {
        canvas.drawCircle(Offset.zero, p.size / 2, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: p.size * 0.7, height: p.size * 1.6),
            const Radius.circular(1.5),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(ConfettiPainter old) => old.pieces != pieces || old.colors != colors;
}
