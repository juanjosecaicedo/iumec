import 'package:material_ui/material_ui.dart';
import 'home_daily_challenge_section.dart';
import 'home_daily_verse_section.dart';
import 'home_word_search_section.dart';

/// The daily content of the home: verse of the day, today's challenge and the word search.
class HomeDailySections extends StatelessWidget {
  const HomeDailySections({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: 14, bottom: 16),
          child: HomeDailyVerseSection(),
        ),
        HomeDailyChallengeSection(),
        HomeWordSearchSection(),
      ],
    );
  }
}
