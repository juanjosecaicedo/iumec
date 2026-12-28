import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iumec/domain/entities/daily_verse.dart';
import 'package:iumec/presentation/widgets/daily_verse/daily_verse_home_card.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  for (final (setting, align) in [
    ('left', TextAlign.left),
    ('center', TextAlign.center),
    ('right', TextAlign.right),
  ]) {
    testWidgets('the home shows the verse aligned as its author chose: $setting', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: DailyVerseHomeCard(
                today: DailyVerseToday(
                  enabled: true,
                  source: 'scheduled',
                  date: '2026-12-28',
                  verse: DailyVerse(
                    id: 1,
                    verseText: 'Dios es amor',
                    referenceBook: '1JN',
                    referenceChapter: 4,
                    referenceVerses: '8',
                    formattedReference: '1 Juan 4:8',
                    bibleVersion: 'RVR1909',
                    themeAlignment: setting,
                  ),
                ),
                isLoading: false,
                error: null,
                onRetry: () {},
                onOpenStory: (_) {},
              ),
            ),
          ),
        ),
      );
      final verse = find.text('“Dios es amor”');
      expect(tester.widget<Text>(verse).textAlign, align);
      // The whole width, or the alignment would not be seen.
      expect(tester.getSize(verse).width, greaterThan(700));
    });
  }
}
