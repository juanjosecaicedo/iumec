import 'package:material_ui/material_ui.dart';
import '../../../../domain/entities/daily_challenge_progress.dart';
import 'challenge_day_dot.dart';

/// The last seven days with the initial of each weekday above its dot.
class ChallengeWeekStrip extends StatelessWidget {
  final List<ChallengeStreakDay> days;

  const ChallengeWeekStrip({super.key, required this.days});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).languageCode;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (final day in days)
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _initial(day.date, locale),
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: cs.onSurfaceVariant),
              ),
              const SizedBox(height: 6),
              ChallengeDayDot(state: day.state),
            ],
          ),
      ],
    );
  }

  static const _es = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];
  static const _en = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  String _initial(DateTime date, String locale) =>
      (locale == 'en' ? _en : _es)[date.weekday - 1];
}
