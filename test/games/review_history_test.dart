import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:iumec/domain/entities/daily_challenge.dart';
import 'package:iumec/domain/entities/daily_challenge_passage.dart';
import 'package:iumec/domain/entities/daily_challenge_ranking.dart';
import 'package:iumec/domain/entities/daily_challenge_summary.dart';
import 'package:iumec/presentation/widgets/daily_challenge/history/history_days.dart';
import 'package:iumec/presentation/widgets/daily_challenge/history/history_scene.dart';
import 'package:iumec/presentation/widgets/daily_challenge/history/history_summary.dart';
import 'package:iumec/presentation/widgets/daily_challenge/history/history_sun.dart';
import 'package:iumec/presentation/widgets/daily_challenge/review/review_bar.dart';
import 'package:iumec/presentation/widgets/daily_challenge/review/review_outcome.dart';
import 'package:iumec/presentation/widgets/daily_challenge/review/review_panel.dart';
import 'package:iumec/presentation/widgets/daily_challenge/review/review_scene.dart';
import 'package:iumec/presentation/widgets/daily_challenge/review/review_sun.dart';
import 'package:iumec/presentation/widgets/daily_challenge/review/review_word.dart';
import 'package:iumec/presentation/widgets/games/stage/game_stage_layout.dart';
import 'package:material_ui/material_ui.dart';

const _options = [
  DailyChallengeOption(id: 1, letter: 'A', text: 'Mahlón y Quelión'),
  DailyChallengeOption(id: 2, letter: 'B', text: 'Ofni y Finees'),
];

DailyChallengeAnswer _answer({bool right = true, bool practice = false, DailyChallengePassageAnswer? passage}) => DailyChallengeAnswer(
      selectedOptionId: right ? 1 : 2,
      correctOptionId: 1,
      isCorrect: right,
      isPractice: practice,
      pointsAwarded: practice ? 0 : (right ? 22 : 2),
      explanation: 'Los dos hijos de Elimelec y Noemí se llamaban Mahlón y Quelión.',
      reference: 'Rut 1:2',
      passage: passage,
    );

DailyChallengePassageAnswer _passage(List<bool> results) => DailyChallengePassageAnswer(
      text: 'uno dos, tres cuatro cinco.',
      blankIndexes: const [1, 4],
      given: const ['dos', 'seis'],
      expected: const ['dos', 'cinco'],
      results: results,
      correctBlanks: results.where((r) => r).length,
      totalBlanks: 2,
    );

DailyChallengeQuestion _question(int id, [DailyChallengeAnswer? answer]) => DailyChallengeQuestion(
      id: id,
      date: DateTime(2026, 12, 26),
      number: id,
      total: 10,
      state: answer == null ? DailyChallengeQuestionState.current : DailyChallengeQuestionState.answered,
      difficulty: 'hard',
      points: 22,
      question: '¿Cómo se llamaban los dos hijos de Elimelec y Noemí? ($id)',
      options: _options,
      answer: answer,
    );

final _days = [
  DailyChallengeHistoryDay(date: DateTime(2026, 12, 26), questions: [_question(1, _answer()), _question(2, _answer(right: false))]),
  DailyChallengeHistoryDay(date: DateTime(2026, 12, 25), questions: [_question(3, _answer(practice: true)), _question(4)]),
];

Widget _app(Widget body) => MaterialApp(
      locale: const Locale('es'),
      supportedLocales: const [Locale('es')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: Scaffold(body: body),
    );

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await initializeDateFormatting('es', null);
  });

  test('the sun tells how the answer went', () {
    ReviewOutcome of(DailyChallengeAnswer a) => ReviewOutcome(a);
    expect((of(_answer()).sunDrop, of(_answer()).good), (0, true));
    expect((of(_answer(right: false)).sunDrop, of(_answer(right: false)).good), (0.46, false));
    expect(of(_answer(passage: _passage([true, true]))).title, '¡Pasaje perfecto!');
    expect(of(_answer(passage: _passage([true, false]))).perfect, isFalse);
  });

  test('practice does not count in the figures of a day', () {
    final first = HistorySummary.of(_days[0]), second = HistorySummary.of(_days[1]);
    expect((first.right, first.total, first.points, first.pending), (1, 2, 24, 0));
    expect((second.right, second.total, second.points, second.pending), (0, 2, 0, 1));
    expect(HistorySummary.pendingIn(_days).single.id, 4);
  });

  test('the signs stay out of a hidden word', () {
    expect(splitWord('cinco.'), ('', 'cinco', '.'));
    expect(splitWord('«él,'), ('«', 'él', ','));
  });

  for (final size in const [Size(360, 600), Size(390, 844), Size(768, 1024), Size(1280, 800)]) {
    testWidgets('a result fits at ${size.width.round()} px and its question is there', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      for (final answer in [_answer(), _answer(right: false), _answer(practice: true), _answer(passage: _passage([true, false]))]) {
        final question = _question(10, answer);
        final outcome = ReviewOutcome(answer);
        await tester.pumpWidget(_app(GameStageLayout(
          key: ValueKey(answer),
          color: Colors.white,
          height: 296,
          bar: ReviewBar(question: question),
          backdrop: ReviewSun(drop: outcome.sunDrop, playId: 0),
          scene: (wide) => ReviewScene(outcome: outcome, wide: wide, playId: 0, onReplay: () {}),
          panel: ReviewPanel(question: question, answer: answer, stats: const DailyChallengeStats(), ranking: true, playId: 0),
        )));
        await tester.pump(const Duration(seconds: 2));
        expect(tester.takeException(), isNull);
        expect(find.text(question.title), findsOneWidget);
        expect(find.text('Racha'), answer.isPractice ? findsNothing : findsOneWidget);
      }
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('the earlier days fit at ${size.width.round()} px, one open at a time', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_app(GameStageLayout(
        color: Colors.white,
        height: 246,
        fromTop: true,
        bar: const SizedBox(height: 44),
        backdrop: const HistorySun(),
        scene: (wide) => HistoryScene(pending: 12, wide: wide, onPractice: () {}),
        panel: HistoryDays(days: _days, onOpen: (_) {}),
      )));
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
      expect(find.textContaining('(1)'), findsOneWidget);
      expect(find.textContaining('(4)'), findsNothing);

      final second = find.textContaining('25 de diciembre');
      await tester.ensureVisible(second);
      await tester.tap(second);
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
      expect(find.textContaining('(1)'), findsNothing);
      expect(find.textContaining('(4)'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
