import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_chat_message.dart';
import '../../../providers/worship_conversation_provider.dart';
import '../../../../domain/entities/chat_poll.dart';
import 'pins/chat_pin_duration_sheet.dart';
import 'reactions/chat_message_overlay.dart';
import 'reactions/chat_reaction_picker.dart';
import 'worship_chat_message_actions.dart';

enum _Action { reply, edit, copy, pin, unpin, delete }

/// What a long press (or right click) on a message offers, as in WhatsApp:
/// react to it, answer it, edit it (one's own, for 15 minutes), copy its text,
/// or delete it.
Future<void> openWorshipChatMessageMenu(
  BuildContext context,
  WorshipConversationProvider provider,
  WorshipChatMessage message, {
  required int memberId,
}) async {
  if (message.isDeleted) return deleteWorshipChatMessage(context, provider, message);
  final pick = await showChatMessageOverlay<_Action>(
    context,
    message: message,
    mine: message.isMine(memberId),
    myEmoji: message.reactionOf(memberId),
    reactions: message.id > 0,
    items: [
      const ChatOverlayItem(_Action.reply, Icons.reply, 'Responder'),
      if (message.isMine(memberId) && message.editableAt(DateTime.now()))
        const ChatOverlayItem(_Action.edit, Icons.edit_outlined, 'Editar'),
      if (message.body.trim().isNotEmpty)
        const ChatOverlayItem(_Action.copy, Icons.copy_outlined, 'Copiar'),
      if (provider.pins.canPin && message.id > 0 && !message.isSystem)
        provider.pins.has(message.id)
            ? const ChatOverlayItem(_Action.unpin, Icons.push_pin, 'Desfijar')
            : const ChatOverlayItem(_Action.pin, Icons.push_pin_outlined, 'Fijar'),
      const ChatOverlayItem(_Action.delete, Icons.delete_outline, 'Eliminar', danger: true),
    ],
  );
  if (pick == null || !context.mounted) return;
  final emoji = pick.more ? await pickChatReaction(context) : pick.emoji;
  if (emoji != null) {
    if (!context.mounted) return;
    final error = await provider.react(message, emoji, memberId: memberId, name: '');
    if (error != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.tr(error))));
    }
    return;
  }
  switch (pick.action) {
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
    case _Action.pin || _Action.unpin:
      final ChatPinDuration? duration = pick.action == _Action.pin ? await pickChatPinDuration(context) : null;
      if (pick.action == _Action.pin && duration == null) return;
      final error = await provider.pin(message, duration);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(context.tr(error ?? (duration == null ? 'Mensaje desfijado' : 'Mensaje fijado'))),
      ));
    case _Action.delete:
      await deleteWorshipChatMessage(context, provider, message);
    case null:
      return;
  }
}
