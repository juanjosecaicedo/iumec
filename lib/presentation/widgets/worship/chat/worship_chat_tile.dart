import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/utils/worship_chat_time.dart';
import '../../../../domain/entities/worship_chat_conversation.dart';
import '../common/worship_avatar.dart';
import '../common/worship_badge.dart';

class WorshipChatTile extends StatelessWidget {
  final WorshipChatConversation chat;
  final VoidCallback onTap;
  const WorshipChatTile({super.key, required this.chat, required this.onTap});

  String _preview(BuildContext context) {
    final m = chat.latestMessage;
    if (m == null) return '';
    if (m.hasAttachment) return context.tr('Archivo adjunto');
    return m.body;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final name = (chat.name == null || chat.name!.isEmpty)
        ? context.tr('Conversación')
        : chat.name!;
    final at = chat.lastMessageAt ?? chat.latestMessage?.createdAt;
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 72),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: cs.outlineVariant)),
        ),
        child: Row(
          children: [
            WorshipAvatar(name, size: 44),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _preview(context),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (at != null)
                  Text(
                    worshipChatListTime(
                      at,
                      DateTime.now(),
                      Localizations.localeOf(context).toString(),
                      yesterday: context.tr('Ayer'),
                    ),
                    style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                  ),
                if (chat.unreadCount > 0) ...[
                  const SizedBox(height: 4),
                  WorshipBadge('${chat.unreadCount}'),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
