import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';

/// Asks before forgetting who the member is.
Future<bool> showNewsLeaveDialog(BuildContext context) async =>
    await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.tr('Cambiar identificación')),
        content: Text(context.tr('¿Deseas salir y buscar otro número de documento?')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(context.tr('Cancelar'))),
          TextButton(onPressed: () => Navigator.pop(dialogContext, true), child: Text(context.tr('Salir'))),
        ],
      ),
    ) ??
    false;
