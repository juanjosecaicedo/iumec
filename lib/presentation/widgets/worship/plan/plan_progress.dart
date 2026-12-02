import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_plan_detail.dart';

/// "4 de 6 confirmados" with a green bar and the pending / declined summary.
class PlanProgress extends StatelessWidget {
  final WorshipPlanDetail plan;
  const PlanProgress({super.key, required this.plan});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final total = plan.assignments.length;
    final pending = plan.pendingCount;
    final declined = plan.declinedCount;
    final summary = [
      if (pending > 0)
        '$pending ${context.tr(pending == 1 ? 'pendiente' : 'pendientes')}',
      if (declined > 0)
        '$declined ${context.tr(declined == 1 ? 'rechazó' : 'rechazaron')}',
    ].join(' · ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${plan.confirmedCount} ${context.tr('de')} $total ${context.tr('confirmados')}',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            Text(
              summary,
              style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: plan.confirmedCount / total,
            minHeight: 8,
            color: cs.primary,
            backgroundColor: cs.surfaceContainer,
          ),
        ),
      ],
    );
  }
}
