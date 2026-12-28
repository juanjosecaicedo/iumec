import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_chat_conversation.dart';
import '../../../providers/member_session_provider.dart';
import '../common/worship_badge.dart';
import '../plan/plan_maybe_read.dart';
import '../../../../core/utils/chat_format.dart';

/// Name, the member's role in it and the last message, for the chats list.
class WorshipChatTileTexts extends StatelessWidget {
  final WorshipChatConversation chat;
  final String name;

  const WorshipChatTileTexts(this.chat, {super.key, required this.name});

  String _preview(BuildContext context) {
    final m = chat.latestMessage;
    if (m == null) {
      return chat.isTeam ? context.tr('Aún no hay mensajes') : '';
    }
    if (m.isDeleted) return context.tr('Se eliminó este mensaje');
    final photo = m.attachments.isNotEmpty && m.attachments.first.isImage;
    final text = m.poll != null
        ? '📊 ${m.body}'
        : m.body.isNotEmpty
        ? chatPlainText(m.body)
        : context.tr(photo ? 'Foto' : 'Archivo adjunto');
    if (m.isSystem) return text;
    final me = maybeProvide<MemberSessionProvider>(context)?.profile?.id;
    if (me != null && m.isMine(me)) return '${context.tr('Tú')}: $text';
    final group = !chat.isMemberDirect && chat.type != 'direct';
    if (!group || m.senderName.isEmpty) return text;
    return '${m.senderName.split(' ').first}: $text';
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final label = chat.viewerLabel;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (chat.isTeam && label != null) ...[
              const SizedBox(width: 6),
              WorshipBadge(context.tr(label)),
            ],
          ],
        ),
        const SizedBox(height: 2),
        Text(
          _preview(context),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
        ),
      ],
    );
  }
}
