import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/grid_line.dart';
import '../../../domain/entities/word_search_play.dart';
import 'ws_drag_recognizer.dart';
import 'ws_grid_painter.dart';

/// The letter grid. A drag from the first to the last letter of a word, in
/// any of the eight directions, selects it; [onSelect] says if it was a word.
class WsGrid extends StatefulWidget {
  final WordSearchPuzzle puzzle;
  final Set<GridCell> found;
  final Set<GridCell> hintCells;
  final Set<GridCell> zone;
  final bool dimFound;
  final String? Function(GridCell start, GridCell end)? onSelect;

  /// The cells under the finger while dragging (empty when the drag ends).
  final ValueChanged<List<GridCell>>? onDrag;

  const WsGrid({
    super.key,
    required this.puzzle,
    required this.found,
    this.hintCells = const {},
    this.zone = const {},
    this.dimFound = false,
    this.onSelect,
    this.onDrag,
  });

  @override
  State<WsGrid> createState() => _WsGridState();
}

class _WsGridState extends State<WsGrid> {
  GridCell? _start;
  GridCell? _end;

  GridCell _cellAt(Offset p, double side) {
    final cell = side / widget.puzzle.size;
    final max = widget.puzzle.size - 1;
    return GridCell((p.dy / cell).floor().clamp(0, max).toInt(), (p.dx / cell).floor().clamp(0, max).toInt());
  }

  void _update(Offset p, double side, {bool start = false}) {
    if (start) _start = _cellAt(p, side);
    final end = snapLine(_start!, _cellAt(p, side), widget.puzzle.size);
    if (end != _end) HapticFeedback.selectionClick();
    setState(() => _end = end);
    widget.onDrag?.call(gridLine(_start!, end) ?? const []);
  }

  /// Ends the drag; a cancelled one (the gesture was taken away) selects nothing.
  void _finish({bool cancel = false}) {
    final word = (!cancel && _start != null && _end != null) ? widget.onSelect?.call(_start!, _end!) : null;
    if (word != null) HapticFeedback.mediumImpact();
    setState(() => _start = _end = null);
    widget.onDrag?.call(const []);
  }

  @override
  Widget build(BuildContext context) {
    final selection = (_start != null && _end != null) ? (gridLine(_start!, _end!) ?? const []).toSet() : <GridCell>{};
    return Semantics(
      label: context.tr('Cuadrícula de letras'),
      child: LayoutBuilder(builder: (context, box) {
        final side = box.maxWidth;
        final enabled = widget.onSelect != null;
        return RawGestureDetector(
          gestures: {
            if (enabled)
              WsDragRecognizer: GestureRecognizerFactoryWithHandlers<WsDragRecognizer>(
                () => WsDragRecognizer(debugOwner: this),
                (r) => r
                  ..onStart = ((d) => _update(d.localPosition, side, start: true))
                  ..onUpdate = ((d) => _update(d.localPosition, side))
                  ..onEnd = ((_) => _finish())
                  ..onCancel = (() => _finish(cancel: true)),
              ),
          },
          child: CustomPaint(
            size: Size.square(side),
            painter: WsGridPainter(
              puzzle: widget.puzzle,
              found: widget.found,
              selection: selection,
              hintCells: widget.hintCells,
              zone: widget.zone,
              dimFound: widget.dimFound,
              colors: WsGridColors.of(Theme.of(context).colorScheme),
            ),
          ),
        );
      }),
    );
  }
}
