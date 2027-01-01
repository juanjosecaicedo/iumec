import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_chat_conversation.dart';
import '../../../providers/worship_chats_provider.dart';

/// Pressing and holding a chat (or a right click): offers to delete it only
/// for the member, asks once more, and deletes it.
Future<void> askDeleteChat(
  BuildContext context,
  WorshipChatConversation chat,
  WorshipChatsProvider provider,
) async {
  final cs = Theme.of(context).colorScheme;
  final messenger = ScaffoldMessenger.of(context);
  final picked = await showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    builder: (sheet) => SafeArea(
      child: ListTile(
        minTileHeight: 56,
        leading: Icon(Icons.delete_outline, color: cs.error),
        title: Text(sheet.tr('Eliminar chat'), style: TextStyle(color: cs.error)),
        onTap: () => Navigator.of(sheet).pop(true),
      ),
    ),
  );
  if (picked != true || !context.mounted) return;
  if (!await _confirm(context)) return;
  final error = await provider.delete(chat);
  if (!context.mounted) return;
  messenger.showSnackBar(
    SnackBar(content: Text(context.tr(error ?? 'Chat eliminado'))),
  );
}

Future<bool> _confirm(BuildContext context) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text(dialog.tr('¿Eliminar este chat?')),
      content: Text(
        dialog.tr('Sus mensajes se borrarán solo para ti. Si alguien vuelve a escribir, el chat aparecerá de nuevo.'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialog).pop(false),
          child: Text(dialog.tr('Cancelar')),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialog).pop(true),
          style: TextButton.styleFrom(foregroundColor: Theme.of(dialog).colorScheme.error),
          child: Text(dialog.tr('Eliminar')),
        ),
      ],
    ),
  );
  return ok == true;
}
