import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';

Future<bool> confirmNewsCommentDeletion(BuildContext context) async =>
    await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.tr('¿Eliminar comentario?')),
        content: Text(context.tr('Se eliminará junto con sus respuestas.')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(context.tr('Cancelar'))),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: Theme.of(dialogContext).colorScheme.error),
            child: Text(context.tr('Eliminar')),
          ),
        ],
      ),
    ) ??
    false;
