import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_position.dart';
import '../common/worship_badge.dart';

class WorshipPositionTile extends StatelessWidget {
  final WorshipPosition position;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const WorshipPositionTile({
    super.key,
    required this.position,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListTile(
      minTileHeight: 64,
      contentPadding: EdgeInsets.zero,
      shape: Border(bottom: BorderSide(color: cs.outlineVariant)),
      title: Text(
        position.name,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: position.leadsWorship
          ? Align(
              alignment: Alignment.centerLeft,
              child: WorshipBadge(
                context.tr('Dirige la alabanza'),
                tone: WorshipTone.positive,
              ),
            )
          : null,
      onTap: onEdit,
      trailing: IconButton(
        tooltip: '${context.tr('Eliminar')} ${position.name}',
        icon: Icon(Icons.delete_outline, color: cs.error),
        onPressed: onDelete,
      ),
    );
  }
}
