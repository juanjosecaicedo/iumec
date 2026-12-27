import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'challenge_league_emblem_paths.dart';
import 'challenge_svg_path.dart';

/// Paints division [level]'s emblem on a 64 × 64 grid scaled to the canvas:
/// a circle (1–2) or a shield (3–6), a laurel from 5, the star on 6, and the
/// drawing inside.
class ChallengeLeagueEmblemPainter extends CustomPainter {
  final int level;
  final Color ink;
  final Color soft;
  final Color accent;
  final Color laurel;
  final bool locked;

  ChallengeLeagueEmblemPainter({
    required this.level,
    required this.ink,
    required this.soft,
    required this.accent,
    required this.laurel,
    required this.locked,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // The grid has 2 units of margin on each side, as in the design.
    final scale = size.shortestSide / 68;
    canvas.scale(scale);
    canvas.translate(2, 2);

    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint();
    final decorated = !locked && level >= 5;
    final gold = !locked && level == 6;

    if (decorated) _laurel(canvas, fill..color = laurel);
    if (gold) canvas.drawPath(parseSvgPath(leagueStarPath), fill..color = accent);

    final shape = level <= 2
        ? (Path()..addOval(Rect.fromCircle(center: const Offset(32, 32), radius: 27)))
        : parseSvgPath(leagueShieldPath);
    canvas.drawPath(shape, fill..color = soft);
    canvas.drawPath(locked ? _dashed(shape) : shape, stroke..strokeWidth = 3..color = ink);

    final drawing = gold ? accent : ink;
    final index = (level - 1).clamp(0, leagueIconPaths.length - 1);
    for (final d in leagueIconPaths[index]) {
      canvas.drawPath(parseSvgPath(d), stroke..strokeWidth = 2.8..color = drawing);
    }
    for (final (x, y, r) in leagueIconDots[index]) {
      canvas.drawCircle(Offset(x, y), r, fill..color = drawing);
    }
  }

  /// [shape] cut in dashes, for a division still ahead.
  Path _dashed(Path shape) {
    final out = Path();
    for (final line in shape.computeMetrics()) {
      for (var at = 0.0; at < line.length; at += 9) {
        out.addPath(line.extractPath(at, math.min(at + 4, line.length)), Offset.zero);
      }
    }
    return out;
  }

  void _laurel(Canvas canvas, Paint paint) {
    const leaves = [(13.0, 40.0), (16.0, 47.0), (21.0, 53.0), (27.0, 57.0)];
    for (final side in const [-1, 1]) {
      for (final (i, (x, y)) in leaves.indexed) {
        canvas.save();
        canvas.translate(32 + side * (32 - x), y);
        canvas.rotate(side * (35 + i * 18) * math.pi / 180);
        canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 6.8, height: 3.4), paint);
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(ChallengeLeagueEmblemPainter old) =>
      old.level != level || old.ink != ink || old.soft != soft || old.locked != locked || old.laurel != laurel;
}
