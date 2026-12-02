import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_plan_assignment.dart';
import '../common/worship_avatar.dart';
import '../common/worship_badge.dart';

/// One person: avatar, name, position (and reason when they declined), status.
class PlanAssignmentRow extends StatelessWidget {
  final WorshipPlanAssignment assignment;
  const PlanAssignmentRow({super.key, required this.assignment});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final a = assignment;
    final reason = a.declineReason;
    final detail = [
      a.positionName,
      if (a.leadsWorship) context.tr('Dirige'),
      if (a.isDeclined && reason != null) '«$reason»',
    ].join(' · ');
    final (label, tone) = switch (a) {
      _ when a.isAccepted => ('Confirmó', WorshipTone.positive),
      _ when a.isDeclined => ('Rechazó', WorshipTone.negative),
      _ => ('Pendiente', WorshipTone.neutral),
    };
    return Container(
      constraints: const BoxConstraints(minHeight: 64),
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: cs.outlineVariant)),
      ),
      child: Row(
        children: [
          WorshipAvatar(a.fullName),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  a.fullName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                Text(
                  detail,
                  style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          WorshipBadge(context.tr(label), tone: tone),
        ],
      ),
    );
  }
}
