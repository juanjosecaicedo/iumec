import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/domain/entities/word_search_play.dart';
import 'package:iumec/presentation/widgets/daily_challenge/play/challenge_hold_button.dart';
import 'package:iumec/presentation/widgets/word_search/ws_grid.dart';
import 'package:iumec/presentation/widgets/word_search/ws_grid_canvas.dart';
import 'package:material_ui/material_ui.dart';

const _puzzle = WordSearchPuzzle(
  id: 1,
  number: 1,
  title: 'Prueba',
  reference: null,
  worldTitle: null,
  difficulty: 'easy',
  size: 4,
  grid: ['LUZA', 'BCDE', 'FGHI', 'JKLM'],
  words: [WordSearchWordItem(word: 'LUZ', display: 'Luz')],
  hiddenPattern: null,
  expectedSeconds: 60,
  hintCosts: [2, 5, 10],
);

void main() {
  Widget hold(VoidCallback onDone, {bool ready = true}) => MaterialApp(
        home: Scaffold(
          body: Center(
            child: ChallengeHoldButton(idleLabel: 'Elige', label: 'Mantén', ready: ready, busy: false, note: 'Un intento', onDone: onDone),
          ),
        ),
      );

  testWidgets('a short press does not send the answer, a long one does', (tester) async {
    var sent = 0;
    await tester.pumpWidget(hold(() => sent++));

    final short = await tester.startGesture(tester.getCenter(find.text('Mantén')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await short.up();
    await tester.pumpAndSettle();
    expect(sent, 0);

    final long = await tester.startGesture(tester.getCenter(find.text('Mantén')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
    await long.up();
    await tester.pumpAndSettle();
    expect(sent, 1);
  });

  testWidgets('it cannot be sent without an option', (tester) async {
    var sent = 0;
    await tester.pumpWidget(hold(() => sent++, ready: false));
    final press = await tester.startGesture(tester.getCenter(find.text('Elige')));
    await tester.pump(const Duration(seconds: 1));
    await press.up();
    expect(sent, 0);
  });

  testWidgets('dragging over the grid selects from the first to the last letter', (tester) async {
    final selected = <(GridCell, GridCell)>[];
    await tester.pumpWidget(MaterialApp(
      home: Center(
        child: SizedBox.square(
          dimension: 400,
          child: WsGrid(
            size: _puzzle.size,
            onSelect: (a, b) {
              selected.add((a, b));
              return a == const GridCell(0, 0) && b == const GridCell(0, 2) ? 'LUZ' : null;
            },
            builder: (selection, missed) => WsGridCanvas(
              puzzle: _puzzle,
              found: const [],
              selection: selection,
              missed: missed,
              hintCells: const {},
              zone: const {},
              dimFound: false,
              celebrating: false,
            ),
          ),
        ),
      ),
    ));
    final corner = tester.getTopLeft(find.byType(WsGrid));

    Future<void> drag(Offset from, Offset to) async {
      final gesture = await tester.startGesture(corner + from);
      await gesture.moveTo(corner + (from + to) / 2);
      await gesture.moveTo(corner + to);
      await gesture.up();
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 500));
    }

    await drag(const Offset(50, 50), const Offset(250, 50));
    await drag(const Offset(50, 50), const Offset(50, 350));
    expect(selected, [
      (const GridCell(0, 0), const GridCell(0, 2)),
      (const GridCell(0, 0), const GridCell(3, 0)),
    ]);
    expect(tester.takeException(), isNull);
  });
}
