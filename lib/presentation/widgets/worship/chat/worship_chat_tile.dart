import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/utils/worship_chat_time.dart';
import '../../../../domain/entities/worship_chat_conversation.dart';
import '../common/worship_badge.dart';
import 'worship_chat_leading.dart';
import 'worship_chat_tile_texts.dart';

class WorshipChatTile extends StatelessWidget {
  final WorshipChatConversation chat;
  final VoidCallback onTap;

  /// Pressing and holding, or a right click: the chat's options.
  final VoidCallback? onLongPress;
  const WorshipChatTile({super.key, required this.chat, required this.onTap, this.onLongPress});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final name = (chat.name == null || chat.name!.isEmpty)
        ? context.tr('Conversación')
        : chat.name!;
    final at = chat.lastMessageAt ?? chat.latestMessage?.createdAt;
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      onSecondaryTap: onLongPress,
      child: Container(
        constraints: const BoxConstraints(minHeight: 72),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: cs.outlineVariant)),
        ),
        child: Row(
          children: [
            WorshipChatLeading(chat, name: name),
            const SizedBox(width: 12),
            Expanded(child: WorshipChatTileTexts(chat, name: name)),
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
                  WorshipBadge(
                    '${chat.unreadCount}',
                    tone: WorshipTone.positive,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
