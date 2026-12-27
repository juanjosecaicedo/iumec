import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../../core/utils/grid_line.dart';
import '../../../design_system.dart';
import '../../../domain/entities/word_search_play.dart';
import 'ws_grid_colors.dart';
import 'ws_grid_motion.dart';

/// Paints the hints, a stroke over each word found and over the drag in
/// progress, and the letters, which jump as [motion] says.
class WsGridPainter extends CustomPainter {
  final WordSearchPuzzle puzzle;
  final List<WordSearchFound> found;
  final (GridCell, GridCell)? selection;
  final bool missed;
  final Set<GridCell> hintCells;
  final Set<GridCell> zone;
  final bool dimFound;
  final WsGridColors colors;
  final WsGridMotion motion;
  final Map<(String, Color, double), TextPainter> letters;

  WsGridPainter({
    required this.puzzle,
    required this.found,
    required this.selection,
    required this.missed,
    required this.hintCells,
    required this.zone,
    required this.dimFound,
    required this.colors,
    required this.motion,
    required this.letters,
  }) : super(repaint: motion.repaint);

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / puzzle.size;
    Offset center(GridCell g) => Offset((g.col + .5) * cell, (g.row + .5) * cell);

    for (final g in zone) {
      final rect = Rect.fromCenter(center: center(g), width: cell - 3, height: cell - 3);
      canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(cell * .22)), Paint()..color = colors.zone);
    }

    final stroke = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = cell * .78;
    final covered = <GridCell>{};
    void line(GridCell a, GridCell b, Color color) {
      covered.addAll(gridLine(a, b) ?? const []);
      // A round cap needs some length to be drawn.
      canvas.drawLine(center(a), center(b) + const Offset(.01, 0), stroke..color = color);
    }

    if (!dimFound) {
      for (final (i, f) in found.indexed) {
        line(f.start, f.end, LuminaFaithDesignSystem.wordTone(i));
      }
    }
    if (selection case (final a, final b)?) {
      line(a, b, missed ? colors.missed : LuminaFaithDesignSystem.wordTone(found.length));
    }

    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = colors.hint;
    final used = dimFound ? {for (final f in found) ...?gridLine(f.start, f.end)} : const <GridCell>{};
    for (final g in hintCells) {
      if (!covered.contains(g)) canvas.drawCircle(center(g), cell * .42 * motion.hintScale, ring);
    }

    final jumping = found.isEmpty ? const <GridCell>[] : gridLine(found.last.start, found.last.end) ?? const <GridCell>[];
    for (var r = 0; r < puzzle.size; r++) {
      for (var c = 0; c < puzzle.size; c++) {
        final g = GridCell(r, c);
        final lift = math.max(motion.hop(jumping.indexOf(g)), motion.wave(r, c, puzzle.size));
        final color = covered.contains(g) ? colors.onStroke : used.contains(g) ? colors.muted : colors.text;
        _letter(canvas, puzzle.letterAt(g), center(g) - Offset(0, lift * cell * .32), 1 + lift * .2, color, cell);
      }
    }
  }

  void _letter(Canvas canvas, String letter, Offset at, double scale, Color color, double cell) {
    final fontSize = (cell * .47).clamp(10.0, 30.0).toDouble();
    final painter = letters[(letter, color, fontSize)] ??= TextPainter(
      text: TextSpan(text: letter, style: TextStyle(color: color, fontSize: fontSize, fontWeight: FontWeight.w700)),
      textDirection: TextDirection.ltr,
    )..layout();
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.scale(scale);
    painter.paint(canvas, Offset(-painter.width / 2, -painter.height / 2));
    canvas.restore();
  }

  @override
  bool shouldRepaint(WsGridPainter old) => true;
}
