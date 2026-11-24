import 'package:material_ui/material_ui.dart';
import '../../design_system.dart';
import '../../domain/entities/volunteer_opportunity.dart';

class VolunteerOpportunityCard extends StatelessWidget {
  final VolunteerOpportunity opportunity;
  final VoidCallback onTap;

  const VolunteerOpportunityCard({
    super.key,
    required this.opportunity,
    required this.onTap,
  });

  static String formatDate(DateTime dt) {
    const months = [
      'Ene',
      'Feb',
      'Mar',
      'Abr',
      'May',
      'Jun',
      'Jul',
      'Ago',
      'Sep',
      'Oct',
      'Nov',
      'Dic',
    ];
    return '${dt.day} ${months[dt.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    final o = opportunity;
    return Container(
      margin: const EdgeInsets.only(bottom: LuminaFaithDesignSystem.spaceSm),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceSm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      o.title,
                      style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  _CapacityBadge(opportunity: o),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.event_outlined,
                    size: 13,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    o.startDate != null
                        ? (o.endDate != null
                              ? '${formatDate(o.startDate!)} - ${formatDate(o.endDate!)}'
                              : formatDate(o.startDate!))
                        : 'Sin fecha',
                    style: Theme.of(context).textTheme.bodySmall!.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (o.timeCommitment != null) ...[
                    const SizedBox(width: 10),
                    Icon(
                      Icons.access_time,
                      size: 13,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        o.timeCommitment!,
                        style: Theme.of(context).textTheme.bodySmall!.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ],
              ),
              if (o.requiredSkills.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: o.requiredSkills
                      .map((s) => _SkillChip(label: s))
                      .toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _CapacityBadge extends StatelessWidget {
  final VolunteerOpportunity opportunity;
  const _CapacityBadge({required this.opportunity});

  @override
  Widget build(BuildContext context) {
    final isFull = opportunity.isFull;
    final bg = isFull ? Theme.of(context).colorScheme.errorContainer : Theme.of(context).colorScheme.primaryContainer;
    final fg = isFull ? Theme.of(context).colorScheme.error : Theme.of(context).colorScheme.primary;
    final label = isFull ? 'Cupo lleno' : '${opportunity.spotsRemaining} cupos';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusFull),
      ),
      child: Text(
        label,
        style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _SkillChip extends StatelessWidget {
  final String label;
  const _SkillChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusFull),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodySmall!.copyWith(
          fontSize: 11,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
