import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/word_search_play.dart';
import '../../providers/word_search_game_provider.dart';
import 'ws_card.dart';
import 'ws_game_actions.dart';
import 'ws_game_progress.dart';
import 'ws_grid.dart';
import 'ws_hidden_panel.dart';
import 'ws_paused_card.dart';
import 'ws_verse_note.dart';
import 'ws_word_chips.dart';

/// The level being played, as in the design: words found and the letters
/// being dragged, the grid in a card, the words, the last verse, and the hint
/// and pause buttons at the bottom; the hidden message once every word is found.
class WsGameBody extends StatelessWidget {
  final WordSearchGameProvider game;

  const WsGameBody({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    final puzzle = game.puzzle!;
    final last = puzzle.words.where((w) => w.word == game.lastFound).firstOrNull;
    final hints = game.hints.toList();
    final zone = <GridCell>{
      for (final h in hints.where((h) => h.zone != null))
        for (var r = h.zone!.rowFrom; r <= h.zone!.rowTo; r++)
          for (var c = h.zone!.colFrom; c <= h.zone!.colTo; c++) GridCell(r, c),
    };
    final error = game.error;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              WsGameProgress(found: game.found.length, total: puzzle.words.length, selection: game.selectionText),
              const SizedBox(height: 10),
              if (game.paused)
                WsPausedCard(onResume: game.togglePause)
              else
                WsCard(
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
              const SizedBox(height: 14),
              if (game.needsHiddenMessage)
                WsHiddenPanel(
                  pattern: puzzle.hiddenPattern!,
                  leftover: game.leftoverLetters,
                  busy: game.busy,
                  onSubmit: (answer) => game.complete(hiddenAnswer: answer),
                )
              else ...[
                WsWordChips(words: puzzle.words, isFound: game.isFound),
                if (last != null && last.reference != null) ...[const SizedBox(height: 14), WsVerseNote(word: last)],
              ],
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(error, style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 13)),
                ),
            ],
          ),
        ),
        if (!game.needsHiddenMessage)
          WsGameActions(
            busy: game.busy || game.allFound,
            paused: game.paused,
            step: game.nextHintStep,
            costs: puzzle.hintCosts,
            onHint: game.requestHint,
            onPause: game.togglePause,
          ),
      ],
    );
  }
}
