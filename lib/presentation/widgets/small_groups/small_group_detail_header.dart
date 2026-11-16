import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/small_group.dart';

class SmallGroupDetailHeader extends StatelessWidget {
  final SmallGroup group;
  final bool submitting;
  final VoidCallback onJoin;
  final VoidCallback onLeave;

  const SmallGroupDetailHeader({
    super.key,
    required this.group,
    required this.submitting,
    required this.onJoin,
    required this.onLeave,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.7)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(group.name,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold)),
            if (group.description?.isNotEmpty ?? false) ...[
              const SizedBox(height: 6),
              Text(group.description!,
                  style: TextStyle(fontSize: 13.5, color: cs.onSurfaceVariant)),
            ],
            if (group.address?.isNotEmpty ?? false) ...[
              const SizedBox(height: 8),
              Row(children: [
                Icon(Icons.location_on_outlined, size: 16, color: cs.onSurfaceVariant),
                const SizedBox(width: 4),
                Expanded(child: Text(group.address!, style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant))),
              ]),
            ],
            const SizedBox(height: 14),
            if (group.isMemberActive && !group.isLeader)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: submitting ? null : onLeave,
                  style: OutlinedButton.styleFrom(foregroundColor: LuminaFaithDesignSystem.error),
                  child: Text(context.tr('Salir de la célula')),
                ),
              )
            else if (group.isMemberPending)
              Text(context.tr('Tu solicitud está pendiente de aprobación.'),
                  style: const TextStyle(color: Color(0xFFD97706), fontWeight: FontWeight.w600))
            else if (!group.isLeader && group.isOpen)
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: LuminaFaithDesignSystem.primary),
                  onPressed: submitting ? null : onJoin,
                  child: Text(context.tr('Unirme a esta célula')),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
