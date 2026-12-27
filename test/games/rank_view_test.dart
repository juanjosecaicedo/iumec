import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iumec/presentation/widgets/games/stage/game_stage_bar.dart';
import 'package:iumec/presentation/widgets/ranking/rank_models.dart';
import 'package:iumec/presentation/widgets/ranking/rank_skin.dart';
import 'package:iumec/presentation/widgets/ranking/rank_tabs.dart';
import 'package:iumec/presentation/widgets/ranking/rank_view.dart';
import 'package:material_ui/material_ui.dart';

RankEntry _e(int rank, String name, {bool me = false}) =>
    RankEntry(rank: rank, name: name, initials: name[0], detail: 'IUMEC Guachené Luz y Verdad', value: 500 - rank * 10, isMe: me);

final _rows = [_e(10, 'Jorge M.'), _e(11, 'Carmen R.'), _e(12, 'Juan', me: true), _e(13, 'Ana R.'), _e(14, 'Luis V.')];
const _up = RankMove(from: 14, to: 12, gained: 30, other: 'Ana R.');

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  group('RankMove', () {
    double Function(int) walked(List<double> steps) => (k) => steps[k];

    test('going up starts below the rows it passes and trades one place at a time', () {
      expect([for (final r in _rows) _up.placeOf(r, walked([0, 0]))], [10, 11, 14, 12, 13]);
      expect([for (final r in _rows) _up.placeOf(r, walked([1, 0]))], [10, 11, 13, 12, 14]);
      expect([for (final r in _rows) _up.placeOf(r, walked([1, 1]))], [10, 11, 12, 13, 14]);
    });

    test('going down is the other way round', () {
      const down = RankMove(from: 11, to: 12, other: 'Carmen R.');
      expect([for (final r in _rows) down.placeOf(r, walked([0]))], [10, 12, 11, 13, 14]);
      expect([for (final r in _rows) down.placeOf(r, walked([1]))], [10, 11, 12, 13, 14]);
    });

    test('a long way is not walked row by row', () {
      const far = RankMove(from: 40, to: 12);
      expect(far.steps, 0);
      expect(far.placeOf(_rows[2], (_) => 0), 12);
    });
  });

  for (final (size, name) in [(const Size(390, 844), 'phone'), (const Size(360, 600), 'short phone'), (const Size(768, 1024), 'tablet'), (const Size(1280, 800), 'computer')]) {
    testWidgets('both rankings fit on a $name and tell the climb', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      for (final skin in RankSkin.values) {
        await tester.pumpWidget(MaterialApp(
          locale: const Locale('es'),
          supportedLocales: const [Locale('es')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: Scaffold(
            body: RankView(
              key: ValueKey(skin),
              skin: skin,
              stageId: 'week',
              moveId: 1,
              move: _up,
              podium: [_e(1, 'Cristian M.'), _e(2, 'Rebeca T.'), _e(3, 'Ana C.')],
              rows: _rows,
              parts: (
                bar: const GameStageBar(title: 'Ranking'),
                tabs: RankTabs(skin: skin, labels: const ['Semana', 'Mes', 'Siempre'], selected: 0, onSelect: (_) {}),
                scope: const Text('Cerca de ti'),
                note: null,
                button: const SizedBox(height: 54, child: Text('Volver')),
                words: (won: 'Ganaste {n} puntos', passedBy: '{name} te pasó por {n} pts'),
              ),
            ),
          ),
        ));
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.text('Ganaste 30 puntos'), findsOneWidget);

        await tester.pump(const Duration(seconds: 5));
        await tester.pump(const Duration(seconds: 1));
        expect(find.text('Subiste 2 puestos y pasaste a Ana R.'), findsOneWidget);
        expect(find.text('Volver'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });
  }
}
