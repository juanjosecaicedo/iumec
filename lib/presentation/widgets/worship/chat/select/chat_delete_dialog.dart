import 'package:material_ui/material_ui.dart';
import '../../../../../core/l10n/app_strings.dart';
import '../../../../providers/worship_chats_provider.dart';
import 'chat_selection.dart';

/// Asks, as WhatsApp does, and deletes the picked chats only for the member.
Future<void> deleteSelectedChats(
  BuildContext context,
  ChatSelection selection,
  WorshipChatsProvider provider,
) async {
  final ids = selection.value.toList();
  if (ids.isEmpty) return;
  final one = ids.length == 1;
  final messenger = ScaffoldMessenger.of(context);
  final ok = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text(
        one ? dialog.tr('¿Eliminar este chat?') : dialog.tr('¿Eliminar {n} chats?').replaceAll('{n}', '${ids.length}'),
      ),
      content: Text(
        dialog.tr('Los mensajes se borrarán solo para ti. Si alguien vuelve a escribir, el chat aparecerá de nuevo.'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialog).pop(false),
          child: Text(dialog.tr('Cancelar')),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialog).pop(true),
          style: TextButton.styleFrom(foregroundColor: Theme.of(dialog).colorScheme.error),
          child: Text(dialog.tr(one ? 'Eliminar chat' : 'Eliminar chats')),
        ),
      ],
    ),
  );
  if (ok != true || !context.mounted) return;
  selection.clear();
  final error = await provider.deleteAll(ids);
  if (!context.mounted) return;
  final done = one ? context.tr('Chat eliminado') : context.tr('{n} chats eliminados').replaceAll('{n}', '${ids.length}');
  messenger.showSnackBar(SnackBar(content: Text(error == null ? done : context.tr(error))));
}
