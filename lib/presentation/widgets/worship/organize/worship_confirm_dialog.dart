import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';

/// Asks for confirmation; true when the person accepts.
Future<bool> showWorshipConfirm(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool destructive = false,
}) async {
  final cs = Theme.of(context).colorScheme;
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(ctx.tr(title)),
      content: Text(ctx.tr(message)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(ctx.tr('Cancelar')),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: destructive
              ? TextButton.styleFrom(foregroundColor: cs.error)
              : null,
          child: Text(ctx.tr(confirmLabel)),
        ),
      ],
    ),
  );
  return result ?? false;
}

void showWorshipMessage(BuildContext context, String? message) {
  if (message == null) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(context.tr(message))));
}
