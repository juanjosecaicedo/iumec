import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';

/// E · Shown once when the assignment is no longer the member's.
class AssignmentChangedNotice extends StatelessWidget {
  final VoidCallback onDismiss;

  const AssignmentChangedNotice({super.key, required this.onDismiss});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 6, 14),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cs.outline),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(Icons.info_outline, size: 22, color: cs.onSurfaceVariant),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.tr('Esta asignación ya no está a tu nombre'), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(
                  context.tr('Fue reasignada, cancelada o venció. Ya no necesitas subir el versículo.'),
                  style: TextStyle(fontSize: 13, height: 1.4, color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: context.tr('Cerrar'),
            onPressed: onDismiss,
            icon: Icon(Icons.close, size: 18, color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
