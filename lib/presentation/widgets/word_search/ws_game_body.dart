import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../providers/word_search_game_provider.dart';
import 'ws_game_actions.dart';
import 'ws_game_board.dart';
import 'ws_hidden_panel.dart';
import 'ws_verse_note.dart';
import 'ws_word_chips.dart';

/// The level being played, as in the design: the grid fixed at the top (never
/// inside the scroll, so drags in every direction select letters), the words
/// and the last verse below it, and the hint and pause buttons at the bottom;
/// the hidden message once every word is found.
class WsGameBody extends StatelessWidget {
  final WordSearchGameProvider game;

  const WsGameBody({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    final puzzle = game.puzzle!;
    final last = puzzle.words.where((w) => w.word == game.lastFound).firstOrNull;
    final error = game.error;

    return LayoutBuilder(builder: (context, box) {
      final side = math.min(box.maxWidth - 32, box.maxHeight * 0.56);
      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: WsGameBoard(game: game, maxSide: side),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              children: [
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
    });
  }
}
