import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/word_search_play.dart';

/// Colors of the grid, taken from the theme by [WsGrid].
class WsGridColors {
  final Color text;
  final Color muted;
  final Color found;
  final Color foundText;
  final Color selection;
  final Color selectionText;
  final Color zone;
  final Color hint;

  const WsGridColors({
    required this.text,
    required this.muted,
    required this.found,
    required this.foundText,
    required this.selection,
    required this.selectionText,
    required this.zone,
    required this.hint,
  });
}

/// Paints the letters, the words found, the drag in progress and the hints.
class WsGridPainter extends CustomPainter {
  final WordSearchPuzzle puzzle;
  final Set<GridCell> found;
  final Set<GridCell> selection;
  final Set<GridCell> hintCells;
  final Set<GridCell> zone;
  final bool dimFound;
  final WsGridColors colors;

  WsGridPainter({
    required this.puzzle,
    required this.found,
    required this.selection,
    required this.hintCells,
    required this.zone,
    required this.dimFound,
    required this.colors,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / puzzle.size;
    for (var r = 0; r < puzzle.size; r++) {
      for (var c = 0; c < puzzle.size; c++) {
        final g = GridCell(r, c);
        final rect = Rect.fromLTWH(c * cell, r * cell, cell, cell).deflate(1.5);
        final fill = selection.contains(g)
            ? colors.selection
            : found.contains(g) && !dimFound
                ? colors.found
                : zone.contains(g) ? colors.zone : null;
        if (fill != null) {
          canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(cell * 0.22)), Paint()..color = fill);
        }
        if (hintCells.contains(g) && !found.contains(g)) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(rect.deflate(1), Radius.circular(cell * 0.22)),
            Paint()..color = colors.hint..style = PaintingStyle.stroke..strokeWidth = 2,
          );
        }
        _letter(canvas, puzzle.letterAt(g), rect, _textColor(g), cell);
      }
    }
  }

  Color _textColor(GridCell g) {
    if (selection.contains(g)) return colors.selectionText;
    if (found.contains(g)) return dimFound ? colors.muted : colors.foundText;
    return colors.text;
  }

  void _letter(Canvas canvas, String letter, Rect rect, Color color, double cell) {
    final painter = TextPainter(
      text: TextSpan(text: letter, style: TextStyle(color: color, fontSize: (cell * 0.46).clamp(10.0, 20.0), fontWeight: FontWeight.w700)),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, rect.center - Offset(painter.width / 2, painter.height / 2));
  }

  @override
  bool shouldRepaint(WsGridPainter old) =>
      old.found.length != found.length ||
      old.selection != selection ||
      old.hintCells.length != hintCells.length ||
      old.zone.length != zone.length ||
      old.dimFound != dimFound ||
      old.colors.text != colors.text;
}
