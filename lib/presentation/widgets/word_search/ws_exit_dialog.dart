import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';

/// Asks before leaving a level half done: the words found are not kept.
Future<bool> confirmWsExit(BuildContext context, {required int found, required int total}) async {
  final text = context
      .tr('Llevas {n} de {total} palabras. Si sales ahora, se pierden.')
      .replaceAll('{n}', '$found')
      .replaceAll('{total}', '$total');
  final leave = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(context.tr('¿Salir del nivel?')),
      content: Text(text),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialogContext, true), child: Text(context.tr('Salir y perder el avance'))),
        FilledButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(context.tr('Seguir jugando'))),
      ],
    ),
  );
  return leave ?? false;
}
