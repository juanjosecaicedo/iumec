import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_challenge_progress.dart';
import 'challenge_day_dot.dart';
import 'challenge_game_card.dart';

/// A month of the streak, one dot per day, with arrows to move between months.
class ChallengeMonthCalendar extends StatelessWidget {
  final DateTime month;
  final List<ChallengeStreakDay> days;
  final ValueChanged<DateTime> onMonthChanged;

  const ChallengeMonthCalendar({super.key, required this.month, required this.days, required this.onMonthChanged});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).languageCode;
    final now = DateTime.now();
    final isCurrent = month.year == now.year && month.month == now.month;
    final lead = DateTime(month.year, month.month).weekday - 1;
    final heads = locale == 'en' ? 'MTWTFSS' : 'LMMJVSD';

    return ChallengeGameCard(
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                tooltip: context.tr('Mes anterior'),
                icon: const Icon(Icons.chevron_left_rounded),
                onPressed: () => onMonthChanged(DateTime(month.year, month.month - 1)),
              ),
              Expanded(
                child: Text(
                  MaterialLocalizations.of(context).formatMonthYear(month),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ),
              IconButton(
                tooltip: context.tr('Mes siguiente'),
                icon: const Icon(Icons.chevron_right_rounded),
                onPressed: isCurrent ? null : () => onMonthChanged(DateTime(month.year, month.month + 1)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 6,
            crossAxisSpacing: 6,
            children: [
              for (final h in heads.split(''))
                Center(child: Text(h, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: cs.onSurfaceVariant))),
              for (var i = 0; i < lead; i++) const SizedBox.shrink(),
              for (final day in days)
                Center(child: ChallengeDayDot(state: day.state, label: '${day.date.day}', size: 34)),
            ],
          ),
        ],
      ),
    );
  }
}
