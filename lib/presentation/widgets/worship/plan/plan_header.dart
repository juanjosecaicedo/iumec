import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/utils/worship_date_format.dart';
import '../../../../domain/entities/worship_plan_detail.dart';
import 'plan_progress.dart';

/// Date, time and how many of the team confirmed.
class PlanHeader extends StatelessWidget {
  final WorshipPlanDetail plan;
  const PlanHeader({super.key, required this.plan});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final end = plan.endsAt;
    final when =
        worshipDayAndTime(locale, plan.startsAt) +
        (end == null ? '' : ' – ${DateFormat.jm(locale).format(end)}');
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 18,
                color: cs.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  when,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ],
          ),
          if (plan.assignments.isNotEmpty) ...[
            const SizedBox(height: 12),
            PlanProgress(plan: plan),
          ],
        ],
      ),
    );
  }
}
