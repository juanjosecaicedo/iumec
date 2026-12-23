import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_chat_message.dart';
import '../../../providers/worship_conversation_provider.dart';
import 'worship_chat_message_actions.dart';

enum _Action { reply, edit, copy, delete }

/// What a long press (or right click) on a message offers, as in WhatsApp:
/// answer it, edit it (one's own, for 15 minutes), copy its text, or delete it.
Future<void> openWorshipChatMessageMenu(
  BuildContext context,
  WorshipConversationProvider provider,
  WorshipChatMessage message, {
  required int memberId,
}) async {
  final edit = message.isMine(memberId) && message.editableAt(DateTime.now());
  final copy = !message.isDeleted && message.body.trim().isNotEmpty;
  final reply = !message.isDeleted;
  if (!reply) return deleteWorshipChatMessage(context, provider, message);
  final action = await showModalBottomSheet<_Action>(
    context: context,
    showDragHandle: true,
    builder: (sheet) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _item(sheet, _Action.reply, Icons.reply, 'Responder'),
          if (edit) _item(sheet, _Action.edit, Icons.edit_outlined, 'Editar'),
          if (copy) _item(sheet, _Action.copy, Icons.copy_outlined, 'Copiar'),
          _item(sheet, _Action.delete, Icons.delete_outline, 'Eliminar'),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
  if (action == null || !context.mounted) return;
  switch (action) {
    case _Action.reply:
      provider.startReply(message);
    case _Action.edit:
      provider.startEdit(message);
    case _Action.copy:
      await Clipboard.setData(ClipboardData(text: message.body));
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('Mensaje copiado'))),
      );
    case _Action.delete:
      await deleteWorshipChatMessage(context, provider, message);
  }
}

Widget _item(BuildContext sheet, _Action action, IconData icon, String label) {
  final cs = Theme.of(sheet).colorScheme;
  final danger = action == _Action.delete;
  return ListTile(
    minTileHeight: 52,
    leading: Icon(icon, color: danger ? cs.error : cs.onSurfaceVariant),
    title: Text(
      sheet.tr(label),
      style: TextStyle(color: danger ? cs.error : cs.onSurface),
    ),
    onTap: () => Navigator.of(sheet).pop(action),
  );
}
