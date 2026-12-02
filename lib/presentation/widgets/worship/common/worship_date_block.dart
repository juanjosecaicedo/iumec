import 'package:material_ui/material_ui.dart';
import '../../../../core/utils/worship_date_format.dart';

/// Month over day, in a rounded neutral block, like the app's other lists.
class WorshipDateBlock extends StatelessWidget {
  final DateTime date;

  const WorshipDateBlock(this.date, {super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    return Container(
      width: 48,
      height: 52,
      decoration: BoxDecoration(
        color: cs.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            worshipMonthShort(locale, date).toUpperCase(),
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 0.4,
              color: cs.onSurfaceVariant,
            ),
          ),
          Text(
            '${date.day}',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
