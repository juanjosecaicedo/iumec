import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_assignment.dart';
import '../common/worship_badge.dart';
import '../common/worship_date_block.dart';

/// One service of the list: date, name, position and my answer.
class AgendaServiceRow extends StatelessWidget {
  final WorshipAssignment assignment;
  final VoidCallback onTap;

  const AgendaServiceRow({
    super.key,
    required this.assignment,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final time = DateFormat.jm(locale).format(assignment.planStartsAt);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            WorshipDateBlock(assignment.planStartsAt),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    assignment.planTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${assignment.positionName} · $time',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            _badge(context),
          ],
        ),
      ),
    );
  }

  Widget _badge(BuildContext context) => switch (assignment.status) {
    WorshipAssignmentStatus.accepted => WorshipBadge(
      context.tr('Confirmado'),
      tone: WorshipTone.positive,
      icon: Icons.check,
    ),
    WorshipAssignmentStatus.declined => WorshipBadge(
      context.tr('Rechazó'),
      tone: WorshipTone.negative,
    ),
    WorshipAssignmentStatus.pending => WorshipBadge(context.tr('Pendiente')),
  };
}
