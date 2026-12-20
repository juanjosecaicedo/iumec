import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:iumec/core/l10n/app_localization_delegates.dart';
import 'package:iumec/domain/entities/daily_verse.dart';
import 'package:iumec/presentation/daily_verse/daily_verse_story_screen.dart';
import 'package:iumec/presentation/widgets/daily_verse/story_frame/story_frame_card.dart';

const _today = DailyVerseToday(
  enabled: true,
  source: 'fallback_library',
  date: '2026-12-20',
  appConfig: DailyVerseAppConfig(storyDurationSeconds: 5),
  verse: DailyVerse(
    id: 21,
    sourceType: 'fallback',
    verseText: 'Dios es nuestro amparo y fortaleza',
    referenceBook: 'Salmos',
    referenceChapter: 46,
    referenceVerses: '1',
    formattedReference: 'Salmos 46:1',
    bibleVersion: 'RVR1960',
    summaryHtml: '<p>Nuestro pronto auxilio</p>',
  ),
);

Future<void> _pumpStory(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('es'),
      supportedLocales: const [Locale('es'), Locale('en')],
      localizationsDelegates: appLocalizationDelegates,
      home: const DailyVerseStoryScreen(today: _today),
    ),
  );
  await tester.pump();
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('on a computer the story is a centered 9:16 card', (tester) async {
    await _pumpStory(tester, const Size(1440, 900));

    final card = tester.getSize(find.byType(StoryFrameCard));
    expect(card.height, lessThanOrEqualTo(900));
    expect(card.width / card.height, closeTo(9 / 16, 0.01));
    expect(card.width, lessThan(600));

    await tester.tap(find.byTooltip('Historia siguiente'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('REFLEXIÓN'), findsOneWidget);
  });

  testWidgets('on a phone the story stays full screen', (tester) async {
    await _pumpStory(tester, const Size(390, 844));

    expect(find.byType(StoryFrameCard), findsNothing);
    expect(find.text('“Dios es nuestro amparo y fortaleza”'), findsOneWidget);
  });
}
