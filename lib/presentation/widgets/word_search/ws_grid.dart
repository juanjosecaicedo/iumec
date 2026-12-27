import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../../../core/game_audio/game_sound.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/grid_line.dart';
import '../../../domain/entities/word_search_play.dart';
import '../games/game_feel.dart';
import 'ws_drag_recognizer.dart';

/// Draws the grid for the drag in progress; [missed] while a wrong word shakes.
typedef WsGridBuilder = Widget Function((GridCell, GridCell)? selection, bool missed);

/// The letter grid's touch: a drag from the first to the last letter of a word,
/// in any of the eight directions, selects it; [onSelect] says if it was a word.
class WsGrid extends StatefulWidget {
  final int size;
  final WsGridBuilder builder;
  final String? Function(GridCell start, GridCell end)? onSelect;

  /// The cells under the finger while dragging (empty when the drag ends).
  final ValueChanged<List<GridCell>>? onDrag;

  const WsGrid({super.key, required this.size, required this.builder, this.onSelect, this.onDrag});

  @override
  State<WsGrid> createState() => _WsGridState();
}

class _WsGridState extends State<WsGrid> {
  (GridCell, GridCell)? _line;
  bool _missed = false;
  Timer? _clear;

  GridCell _cellAt(Offset p, double side) {
    int at(double v) => (v / side * widget.size).floor().clamp(0, widget.size - 1).toInt();
    return GridCell(at(p.dy), at(p.dx));
  }

  void _update(Offset p, double side, {bool begin = false}) {
    if (begin) _clear?.cancel();
    final under = _cellAt(p, side);
    final start = begin ? under : _line?.$1;
    if (start == null) return;
    final end = snapLine(start, under, widget.size);
    if (!begin && end == _line?.$2) return;
    final cells = gridLine(start, end) ?? const <GridCell>[];
    GameFeel.play(GameSound.letter, step: cells.length - 1);
    GameFeel.tick();
    _missed = false;
    setState(() => _line = (start, end));
    widget.onDrag?.call(cells);
  }

  /// Ends the drag; a cancelled one (the gesture was taken away) selects nothing.
  void _finish({bool cancel = false}) {
    final line = _line;
    if (line == null) return;
    final word = cancel ? null : widget.onSelect?.call(line.$1, line.$2);
    widget.onDrag?.call(const []);
    if (word != null) {
      GameFeel.play(GameSound.word);
      GameFeel.strong();
    } else if (!cancel && line.$1 != line.$2) {
      GameFeel.play(GameSound.miss);
      GameFeel.light();
      _clear = Timer(const Duration(milliseconds: 420), () => setState(() => _line = null));
      return setState(() => _missed = true);
    }
    setState(() => _line = null);
  }

  @override
  void dispose() {
    _clear?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.tr('Cuadrícula de letras'),
      child: LayoutBuilder(builder: (context, box) {
        final side = box.maxWidth;
        return RawGestureDetector(
          gestures: {
            if (widget.onSelect != null)
              WsDragRecognizer: wsDrag(
                debugOwner: this,
                onStart: (p) => _update(p, side, begin: true),
                onUpdate: (p) => _update(p, side),
                onEnd: _finish,
                onCancel: () => _finish(cancel: true),
              ),
          },
          child: SizedBox.square(dimension: side, child: widget.builder(_line, _missed)),
        );
      }),
    );
  }
}
