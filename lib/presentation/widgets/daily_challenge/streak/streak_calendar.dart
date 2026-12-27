import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge_progress.dart';
import 'streak_calendar_title.dart';
import 'streak_day.dart';
import 'streak_run.dart';

/// A month of the streak, one circle per day, with what each color means.
class StreakCalendar extends StatelessWidget {
  final ChallengeStreakInfo streak;
  final DateTime month;
  final ValueChanged<DateTime> onMonth;

  const StreakCalendar({super.key, required this.streak, required this.month, required this.onMonth});

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    final now = DateTime.now();
    final current = month.year == now.year && month.month == now.month;
    final start = current ? streakStart(streak, streak.days) : null;
    final heads = (Localizations.localeOf(context).languageCode == 'en' ? 'MTWTFSS' : 'LMMJVSD').split('');
    final lead = DateTime(month.year, month.month).weekday - 1;

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      StreakCalendarTitle(month: month, start: start, days: streak.days, onMonth: onMonth),
      const SizedBox(height: 8),
      GridView(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, mainAxisExtent: 38, mainAxisSpacing: 6, crossAxisSpacing: 6),
        padding: EdgeInsets.zero,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          for (final h in heads) Align(alignment: const Alignment(0, .6), child: Text(h, style: GamePalette.text(12, weight: FontWeight.w700, color: c.muted))),
          for (var i = 0; i < lead; i++) const SizedBox.shrink(),
          for (final day in streak.days)
            Center(child: StreakDay(day: day, running: start == null || !day.date.isBefore(start))),
        ],
      ),
      const SizedBox(height: 12),
      Wrap(spacing: 16, runSpacing: 6, children: [
        _legend(context, GamePalette.streakDay, 'Respondido'),
        _legend(context, GamePalette.covered, 'Protegido'),
      ]),
    ]);
  }

  Widget _legend(BuildContext context, Color color, String text) => Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 14, height: 14, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(context.tr(text), style: GamePalette.text(13, color: GamePalette.of(context).muted)),
      ]);
}
