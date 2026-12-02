import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_assignment.dart';
import '../common/worship_badge.dart';
import 'agenda_date_line.dart';
import 'agenda_position_box.dart';

/// The invitation waiting for an answer, with its two buttons.
class AgendaInvitationCard extends StatelessWidget {
  final WorshipAssignment assignment;
  final bool busy;
  final VoidCallback onOpen;
  final VoidCallback onDecline;
  final VoidCallback onAccept;

  const AgendaInvitationCard({
    super.key,
    required this.assignment,
    required this.busy,
    required this.onOpen,
    required this.onDecline,
    required this.onAccept,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border.all(color: cs.outlineVariant),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              WorshipBadge(context.tr('Por confirmar')),
              if (assignment.publishedBy != null)
                Flexible(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Text(
                      '${context.tr('Te invitó')} ${assignment.publishedBy}',
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: onOpen,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  assignment.planTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                AgendaDateLine(assignment.planStartsAt),
                const SizedBox(height: 12),
                AgendaPositionBox(assignment),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: busy ? null : onDecline,
                  child: Text(context.tr('Rechazar')),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: busy ? null : onAccept,
                  child: Text(context.tr('Confirmar')),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
