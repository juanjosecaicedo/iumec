import 'package:material_ui/material_ui.dart';
import '../../../../domain/entities/daily_challenge_progress.dart';
import 'challenge_calendar_header.dart';
import 'challenge_calendar_legend.dart';
import 'challenge_day_dot.dart';
import 'challenge_game_card.dart';

/// A month of the streak, one numbered dot per day, with arrows to move
/// between months and a legend below.
class ChallengeMonthCalendar extends StatelessWidget {
  final DateTime month;
  final List<ChallengeStreakDay> days;
  final ValueChanged<DateTime> onMonthChanged;

  const ChallengeMonthCalendar({super.key, required this.month, required this.days, required this.onMonthChanged});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).languageCode;
    final lead = DateTime(month.year, month.month).weekday - 1;
    final heads = locale == 'en' ? 'MTWTFSS' : 'LMMJVSD';

    return ChallengeGameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ChallengeCalendarHeader(
            month: month,
            answered: days.where((d) => d.state == 'answered').length,
            frozen: days.where((d) => d.state == 'frozen').length,
            onMonthChanged: onMonthChanged,
          ),
          const SizedBox(height: 8),
          // Rows keep the dot's height however wide the card gets.
          GridView(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisExtent: 42,
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
            ),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (final h in heads.split(''))
                Center(child: Text(h, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: cs.onSurfaceVariant))),
              for (var i = 0; i < lead; i++) const SizedBox.shrink(),
              for (final day in days)
                Center(child: ChallengeDayDot(state: day.state, label: '${day.date.day}', size: 36)),
            ],
          ),
          const SizedBox(height: 12),
          const ChallengeCalendarLegend(),
        ],
      ),
    );
  }
}
