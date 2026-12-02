import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';

/// Asks before publishing or deleting; [destructive] paints the action red.
Future<bool> confirmPlanAction(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
  bool destructive = false,
}) async {
  final cs = Theme.of(context).colorScheme;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(context.tr(title)),
      content: Text(context.tr(message)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(context.tr('Cancelar')),
        ),
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          style: destructive
              ? TextButton.styleFrom(foregroundColor: cs.error)
              : null,
          child: Text(context.tr(action)),
        ),
      ],
    ),
  );
  return ok == true;
}
