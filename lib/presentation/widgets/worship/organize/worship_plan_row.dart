import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/utils/worship_date_format.dart';
import '../../../../domain/entities/worship_plan_summary.dart';
import '../common/worship_badge.dart';
import '../common/worship_date_block.dart';

/// A plan in the scheduler's list: date, title, when and its state.
class WorshipPlanRow extends StatelessWidget {
  final WorshipPlanSummary plan;
  final VoidCallback onTap;

  const WorshipPlanRow({super.key, required this.plan, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            WorshipDateBlock(plan.startsAt),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    plan.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                  Text(
                    '${worshipDayAndTime(locale, plan.startsAt)} · '
                    '${plan.assignmentsCount} ${context.tr('personas')}',
                    style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            WorshipBadge(
              context.tr(plan.isDraft ? 'Borrador' : 'Publicada'),
              tone: plan.isDraft ? WorshipTone.neutral : WorshipTone.positive,
            ),
          ],
        ),
      ),
    );
  }
}
