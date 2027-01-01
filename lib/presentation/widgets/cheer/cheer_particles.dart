import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

/// One piece thrown from the button: direction, speed, spin, size and color.
/// Those without a color are the emoji of the button.
typedef CheerPiece = ({double angle, double speed, double spin, double size, double delay, int? color});

/// [confetti] pieces and [emojis] copies of the emoji, thrown upwards in a fan.
/// From a fixed seed, so every burst looks the same.
List<CheerPiece> cheerPieces({int confetti = 30, int emojis = 5, required int colors, int seed = 11}) {
  final r = math.Random(seed);
  CheerPiece piece(double spread, double speed, double size, double delay, int? color) => (
        angle: -math.pi / 2 + (r.nextDouble() - 0.5) * spread,
        speed: speed,
        spin: (r.nextBool() ? 1 : -1) * (color == null ? 0.4 : 3 + r.nextDouble() * 5),
        size: size,
        delay: delay,
        color: color,
      );
  return [
    for (var i = 0; i < confetti; i++)
      piece(math.pi * 1.1, 130 + r.nextDouble() * 170, 6 + r.nextDouble() * 4, 0, i % colors),
    for (var i = 0; i < emojis; i++)
      piece(math.pi * 0.7, 190 + r.nextDouble() * 110, 24 + r.nextDouble() * 8, i * 0.04, null),
  ];
}

/// Throws the pieces from the center of the canvas; they slow down, fall and
/// fade out as [progress] goes from 0 to 1.
class CheerPainter extends CustomPainter {
  final Animation<double> progress;
  final List<CheerPiece> pieces;
  final List<Color> colors;
  final TextPainter emoji;

  /// The size [emoji] was laid out at.
  final double emojiSize;

  CheerPainter({
    required this.progress,
    required this.pieces,
    required this.colors,
    required this.emoji,
    required this.emojiSize,
  }) : super(repaint: progress);

  static const _fall = 150.0;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (final p in pieces) {
      final t = ((progress.value - p.delay) / (1 - p.delay)).clamp(0.0, 1.0);
      if (t == 0 || t == 1) continue;
      final reach = p.speed * Curves.easeOutCubic.transform(t);
      canvas.save();
      canvas.translate(
        size.width / 2 + math.cos(p.angle) * reach,
        size.height / 2 + math.sin(p.angle) * reach + _fall * t * t,
      );
      canvas.rotate(p.spin * t);
      final color = p.color;
      if (color == null) {
        // An emoji cannot be painted see-through, so it leaves by shrinking.
        final grow = t < 0.15 ? t / 0.15 : (t > 0.7 ? (1 - t) / 0.3 : 1.0);
        canvas.scale(grow * p.size / emojiSize);
        emoji.paint(canvas, Offset(-emoji.width / 2, -emoji.height / 2));
      } else {
        paint.color = colors[color].withValues(alpha: t > 0.65 ? (1 - t) / 0.35 : 1);
        final rect = Rect.fromCenter(center: Offset.zero, width: p.size * 0.7, height: p.size * 1.5);
        canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(1.5)), paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(CheerPainter old) => old.pieces != pieces || old.colors != colors || old.emoji != emoji;
}
