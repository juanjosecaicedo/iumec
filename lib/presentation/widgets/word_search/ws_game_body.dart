import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/word_search_play.dart';
import '../../providers/word_search_game_provider.dart';
import 'ws_game_actions.dart';
import 'ws_game_header.dart';
import 'ws_grid.dart';
import 'ws_hidden_panel.dart';
import 'ws_verse_note.dart';
import 'ws_word_chips.dart';

/// The level being played: header, grid, words, the last verse and hints, or
/// the hidden message once every word is found.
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
    final nextStep = hints.where((h) => h.word == _nextWord(puzzle)).firstOrNull?.step ?? 0;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        WsGameHeader(puzzle: puzzle, elapsed: () => game.elapsed, running: game.result == null && !game.allFound),
        const SizedBox(height: 16),
        WsGrid(
          puzzle: puzzle,
          found: game.foundCells,
          zone: zone,
          hintCells: {for (final h in hints) ...h.cells},
          dimFound: game.needsHiddenMessage,
          onSelect: game.allFound ? null : game.select,
        ),
        const SizedBox(height: 16),
        if (game.needsHiddenMessage)
          WsHiddenPanel(
            pattern: puzzle.hiddenPattern!,
            leftover: game.leftoverLetters,
            busy: game.busy,
            onSubmit: (answer) => game.complete(hiddenAnswer: answer),
          ),
        if (game.needsHiddenMessage && game.error != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(game.error!, style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 13)),
          ),
        if (!game.needsHiddenMessage) ...[
          WsWordChips(words: puzzle.words, isFound: game.isFound),
          if (last != null && last.reference != null) ...[const SizedBox(height: 16), WsVerseNote(word: last)],
          const SizedBox(height: 16),
          WsGameActions(
            busy: game.busy || game.allFound,
            nextCost: nextStep < puzzle.hintCosts.length ? puzzle.hintCosts[nextStep] : null,
            error: game.error,
            onHint: game.requestHint,
          ),
        ],
      ],
    );
  }

  String? _nextWord(WordSearchPuzzle puzzle) =>
      puzzle.words.where((w) => !game.isFound(w.word)).firstOrNull?.word;
}
