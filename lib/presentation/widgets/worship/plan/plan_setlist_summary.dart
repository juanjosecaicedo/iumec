import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_plan_detail.dart';
import '../../../providers/member_session_provider.dart';
import 'plan_maybe_read.dart';
import 'setlist_editor_nav.dart';

/// "22 min en total · Diriges tú" and, for those who may edit, "Editar".
class PlanSetlistSummary extends StatelessWidget {
  final WorshipPlanDetail plan;
  const PlanSetlistSummary({super.key, required this.plan});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final me = maybeProvide<MemberSessionProvider>(context)?.profile?.id;
    final minutes = plan.totalMinutes;
    final text = [
      if (minutes > 0) '$minutes ${context.tr('min en total')}',
      if (me != null && plan.isLedBy(me)) context.tr('Diriges tú'),
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              text,
              style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
            ),
          ),
          if (plan.canEditSetlist)
            OutlinedButton.icon(
              onPressed: () => openSetlistEditor(context, plan),
              icon: const Icon(Icons.edit_outlined, size: 16),
              label: Text(context.tr('Editar')),
            ),
        ],
      ),
    );
  }
}
