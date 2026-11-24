import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/small_group.dart';

class SmallGroupCard extends StatelessWidget {
  final SmallGroup group;
  final VoidCallback onTap;

  const SmallGroupCard({super.key, required this.group, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final schedule = [group.meetingDay, group.meetingTime]
        .where((e) => e != null && e.isNotEmpty)
        .join(' • ');

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.7)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      group.name,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  if (group.isLeader)
                    _Badge(context.tr('Líder'), LuminaFaithDesignSystem.textPrimary)
                  else if (group.isMemberActive)
                    _Badge(context.tr('Miembro'), LuminaFaithDesignSystem.textPrimary)
                  else if (group.isMemberPending)
                    _Badge(context.tr('Pendiente'), LuminaFaithDesignSystem.textPrimary),
                ],
              ),
              if (schedule.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(schedule,
                    style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant)),
              ],
              if (group.address?.isNotEmpty ?? false) ...[
                const SizedBox(height: 4),
                Text(group.address!,
                    style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ],
              const SizedBox(height: 8),
              Text('${group.membersCount} ${context.tr('miembros')}',
                  style: TextStyle(
                      fontSize: 12,
                      color: cs.onSurfaceVariant,
                      fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  const _Badge(this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(label,
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
    );
  }
}
