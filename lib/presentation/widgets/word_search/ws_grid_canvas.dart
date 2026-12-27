import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/word_search_play.dart';
import '../daily_challenge/motion/challenge_motion.dart';
import 'ws_grid_colors.dart';
import 'ws_grid_motion.dart';
import 'ws_grid_painter.dart';

/// The grid's drawing, moving when something happens in it: a word found, a
/// wrong one, a new hint or the end of the level.
class WsGridCanvas extends StatefulWidget {
  final WordSearchPuzzle puzzle;

  /// In the order they were found.
  final List<WordSearchFound> found;
  final (GridCell, GridCell)? selection;
  final bool missed;
  final Set<GridCell> hintCells;
  final Set<GridCell> zone;
  final bool dimFound;
  final bool celebrating;

  const WsGridCanvas({
    super.key,
    required this.puzzle,
    required this.found,
    required this.selection,
    required this.missed,
    required this.hintCells,
    required this.zone,
    required this.dimFound,
    required this.celebrating,
  });

  @override
  State<WsGridCanvas> createState() => _WsGridCanvasState();
}

class _WsGridCanvasState extends State<WsGridCanvas> with TickerProviderStateMixin {
  late final WsGridMotion _motion = WsGridMotion(this);
  final _letters = <(String, Color, double), TextPainter>{};

  @override
  void didUpdateWidget(WsGridCanvas old) {
    super.didUpdateWidget(old);
    if (ChallengeMotion.reduced(context)) return;
    if (widget.found.length > old.found.length) _motion.playHop();
    if (widget.missed && !old.missed) _motion.playShake();
    if (widget.celebrating && !old.celebrating) _motion.playWave();
    if (widget.hintCells.difference(old.hintCells).isNotEmpty) _motion.playHint();
  }

  @override
  void dispose() {
    _motion.dispose();
    for (final painter in _letters.values) {
      painter.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _motion.shaking,
      builder: (context, child) => Transform.translate(offset: Offset(_motion.dx, 0), child: child),
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: WsGridPainter(
            puzzle: widget.puzzle,
            found: widget.found,
            selection: widget.selection,
            missed: widget.missed,
            hintCells: widget.hintCells,
            zone: widget.zone,
            dimFound: widget.dimFound,
            colors: WsGridColors.of(context),
            motion: _motion,
            letters: _letters,
          ),
        ),
      ),
    );
  }
}
