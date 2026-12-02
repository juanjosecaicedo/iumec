import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_template.dart';
import 'worship_template_text.dart';

/// One template: name, summary and the actions the person is allowed.
class WorshipTemplateTile extends StatelessWidget {
  final WorshipTemplate template;
  final VoidCallback? onUse;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const WorshipTemplateTile({
    super.key,
    required this.template,
    this.onUse,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border.all(color: cs.outlineVariant),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  template.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  worshipTemplateSummary(context, template),
                  style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
          if (onUse != null)
            FilledButton.tonal(
              onPressed: onUse,
              child: Text(context.tr('Usar')),
            ),
          if (onEdit != null)
            IconButton(
              tooltip: '${context.tr('Editar')} ${template.name}',
              icon: const Icon(Icons.edit_outlined),
              onPressed: onEdit,
            ),
          if (onDelete != null)
            IconButton(
              tooltip: '${context.tr('Eliminar')} ${template.name}',
              icon: Icon(Icons.delete_outline, color: cs.error),
              onPressed: onDelete,
            ),
        ],
      ),
    );
  }
}
