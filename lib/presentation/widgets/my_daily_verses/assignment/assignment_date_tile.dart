import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/utils/daily_verse_dates.dart';

/// Month and day of the assigned date, on the dark assignment card.
class AssignmentDateTile extends StatelessWidget {
  final String assignedDate;

  const AssignmentDateTile({super.key, required this.assignedDate});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final (month, day) = DailyVerseDates.tile(assignedDate, english: AppStrings.of(context).isEnglish);
    return Container(
      width: 56,
      height: 60,
      decoration: BoxDecoration(
        color: cs.onInverseSurface.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(month, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: cs.onInverseSurface.withValues(alpha: 0.8))),
          Text(day, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, height: 1.15, color: cs.onInverseSurface)),
        ],
      ),
    );
  }
}
