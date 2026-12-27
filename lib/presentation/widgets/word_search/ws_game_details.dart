import 'package:material_ui/material_ui.dart';
import '../../providers/word_search_game_provider.dart';
import 'fx/ws_fx.dart';
import 'ws_hidden_panel.dart';
import 'ws_verse_note.dart';
import 'ws_word_chips.dart';

/// What goes with the grid: the words and the last verse, or the hidden
/// message once every word is found, and the last error. Scrolls on its own,
/// never together with the grid.
class WsGameDetails extends StatelessWidget {
  final WordSearchGameProvider game;
  final WsFx fx;
  final EdgeInsetsGeometry padding;

  const WsGameDetails({super.key, required this.game, required this.fx, required this.padding});

  @override
  Widget build(BuildContext context) {
    final puzzle = game.puzzle!;
    final last = puzzle.words.where((w) => w.word == fx.landed.lastOrNull).firstOrNull;
    final error = game.error;

    return ListView(
      padding: padding,
      children: [
        if (game.needsHiddenMessage && fx.finished)
          WsHiddenPanel(
            pattern: puzzle.hiddenPattern!,
            leftover: game.leftoverLetters,
            busy: game.busy,
            onSubmit: (answer) => game.complete(hiddenAnswer: answer),
          )
        else ...[
          WsWordChips(game: game, fx: fx),
          if (last != null && last.reference != null) ...[const SizedBox(height: 14), WsVerseNote(word: last)],
        ],
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(error, style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 13)),
          ),
      ],
    );
  }
}
