import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_reminder_rule.dart';
import 'worship_template_text.dart';

/// One reminder rule with the template it is limited to, if any.
class WorshipReminderRuleTile extends StatelessWidget {
  final WorshipReminderRule rule;
  final String? templateName;
  final VoidCallback onEdit;
  final VoidCallback? onDelete;

  const WorshipReminderRuleTile({
    super.key,
    required this.rule,
    this.templateName,
    required this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListTile(
      minTileHeight: 64,
      contentPadding: EdgeInsets.zero,
      shape: Border(bottom: BorderSide(color: cs.outlineVariant)),
      onTap: onEdit,
      title: Text(
        worshipReminderSummary(context, rule),
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
      ),
      subtitle: Text(
        templateName ?? context.tr('Todas las programaciones'),
        style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
      ),
      trailing: IconButton(
        tooltip: context.tr('Eliminar regla'),
        icon: Icon(Icons.delete_outline, color: cs.error),
        onPressed: onDelete,
      ),
    );
  }
}
