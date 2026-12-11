import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/word_search_play.dart';
import '../../widgets/word_search/ws_hidden_reveal.dart';
import '../../widgets/word_search/ws_result_actions.dart';
import '../../widgets/word_search/ws_result_header.dart';
import '../../widgets/word_search/ws_result_stats.dart';
import '../../widgets/word_search/ws_result_verses.dart';
import 'word_search_routes.dart';

/// A finished level: stars, time and points, the hidden message, the verses
/// and the way on: next level, play it again or back to the map.
class WordSearchResultScreen extends StatelessWidget {
  final WordSearchPuzzle puzzle;
  final WordSearchLevelResult result;

  const WordSearchResultScreen({super.key, required this.puzzle, required this.result});

  @override
  Widget build(BuildContext context) {
    final next = result.next;
    final nextLabel = next == null
        ? null
        : next.playable
            ? context.tr('Siguiente · Nivel {n}').replaceAll('{n}', '${next.number}')
            : context.tr('Te faltan {n} ★ para el siguiente mundo').replaceAll('{n}', '${next.starsMissing}');
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Sopa bíblica'))),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                children: [
                  WsResultHeader(puzzle: puzzle, result: result),
                  const SizedBox(height: 20),
                  WsResultStats(result: result),
                  if (result.hidden != null) ...[const SizedBox(height: 16), WsHiddenReveal(hidden: result.hidden!)],
                  const SizedBox(height: 20),
                  WsResultVerses(verses: result.verses),
                ],
              ),
            ),
            WsResultActions(
              nextLabel: nextLabel,
              onNext: next != null && next.playable ? () => openWordSearchLevel(context, next.id, replace: true) : null,
              onReplay: () => openWordSearchLevel(context, puzzle.id, replace: true),
              onMap: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
