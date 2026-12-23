import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_chat_message.dart';
import '../../../providers/worship_conversation_provider.dart';
import 'worship_chat_bar_banner.dart';

/// The banner over the message bar: the message being answered or edited.
Widget? worshipChatBannerFor(
  BuildContext context,
  WorshipConversationProvider provider,
  int memberId,
) {
  final editing = provider.editing;
  if (editing != null) {
    return WorshipChatBarBanner(
      icon: Icons.edit_outlined,
      title: context.tr('Editar mensaje'),
      text: editing.body,
      cancelTooltip: 'Cancelar edición',
      onCancel: provider.cancelEdit,
    );
  }
  final reply = provider.replyingTo;
  if (reply == null) return null;
  return WorshipChatBarBanner(
    icon: Icons.reply,
    title: reply.isMine(memberId)
        ? context.tr('Respondiendo a tu mensaje')
        : context
              .tr('Respondiendo a {name}')
              .replaceAll('{name}', reply.senderName.split(' ').first),
    text: _excerpt(context, reply),
    cancelTooltip: 'Cancelar respuesta',
    onCancel: provider.cancelReply,
  );
}

String _excerpt(BuildContext context, WorshipChatMessage m) {
  if (m.body.trim().isNotEmpty) return m.body;
  final image = m.attachments.any((a) => a.isImage);
  return context.tr(image ? 'Foto' : 'Archivo adjunto');
}
