import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/word_search_play.dart';
import '../../providers/word_search_game_provider.dart';
import 'ws_card.dart';
import 'ws_game_progress.dart';
import 'ws_grid.dart';
import 'ws_paused_card.dart';

/// The words count, the letters being dragged and the grid. It sits outside
/// any scroll view on purpose: inside one, the scroll took vertical and
/// diagonal drags and words could only be selected horizontally.
class WsGameBoard extends StatelessWidget {
  final WordSearchGameProvider game;

  /// Largest side the grid may take, so the words below stay in view.
  final double maxSide;

  const WsGameBoard({super.key, required this.game, required this.maxSide});

  @override
  Widget build(BuildContext context) {
    final puzzle = game.puzzle!;
    final hints = game.hints.toList();
    final zone = <GridCell>{
      for (final h in hints.where((h) => h.zone != null))
        for (var r = h.zone!.rowFrom; r <= h.zone!.rowTo; r++)
          for (var c = h.zone!.colFrom; c <= h.zone!.colTo; c++) GridCell(r, c),
    };

    return Column(
      children: [
        WsGameProgress(found: game.found.length, total: puzzle.words.length, selection: game.selectionText),
        const SizedBox(height: 8),
        Center(
          child: SizedBox.square(
            dimension: maxSide,
            child: game.paused
                ? WsPausedCard(onResume: game.togglePause)
                : MouseRegion(
                    // On a computer the grid is played with the mouse: a precise cursor over the letters.
                    cursor: SystemMouseCursors.precise,
                    child: WsCard(
                      padding: const EdgeInsets.all(6),
                      child: WsGrid(
                        puzzle: puzzle,
                        found: game.foundCells,
                        zone: zone,
                        hintCells: {for (final h in hints) ...h.cells},
                        dimFound: game.needsHiddenMessage,
                        onSelect: game.allFound ? null : game.select,
                        onDrag: game.showSelection,
                      ),
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}
