import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_strings.dart';
Future<bool?> showMemberLogoutDialog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      title: Text(context.tr('Cambiar identificación')),
      content: Text(context.tr('¿Deseas salir y buscar otro número de documento?')),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(context.tr('Cancelar')),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(context.tr('Salir')),
        ),
      ],
    ),
  );
}
