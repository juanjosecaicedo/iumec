import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_plan_summary.dart';
import '../../../../domain/entities/worship_position.dart';
import '../common/worship_avatar.dart';
import 'worship_dashed_avatar.dart';

/// A position and who is on it. Empty slots open the chooser when tapped.
class WorshipSlotRow extends StatelessWidget {
  final WorshipPosition position;
  final WorshipScheduledPerson? person;
  final VoidCallback onAdd;
  final VoidCallback? onRemove;
  final bool showAdd;

  const WorshipSlotRow({
    super.key,
    required this.position,
    this.person,
    required this.onAdd,
    this.onRemove,
    this.showAdd = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final who = person;
    final lead = position.leadsWorship ? ' · ${context.tr('Dirige')}' : '';
    return InkWell(
      onTap: who == null ? onAdd : null,
      child: Container(
        constraints: const BoxConstraints(minHeight: 64),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: cs.outlineVariant)),
        ),
        child: Row(
          children: [
            who == null
                ? const WorshipDashedAvatar()
                : WorshipAvatar(who.fullName),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    position.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                  Text(
                    who == null
                        ? context.tr('Sin asignar')
                        : '${who.fullName}$lead',
                    style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            if (showAdd)
              IconButton(
                tooltip: context.tr('Agregar persona'),
                onPressed: onAdd,
                icon: const Icon(Icons.add),
              ),
            if (onRemove != null)
              IconButton(
                tooltip: context.tr('Quitar'),
                onPressed: onRemove,
                icon: Icon(Icons.close, color: cs.onSurfaceVariant),
              ),
          ],
        ),
      ),
    );
  }
}
