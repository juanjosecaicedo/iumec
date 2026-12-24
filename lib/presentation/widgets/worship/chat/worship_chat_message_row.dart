import 'package:material_ui/material_ui.dart';
import '../../../../domain/entities/worship_chat_message.dart';
import 'reactions/chat_hover_react.dart';
import 'worship_chat_bubble.dart';
import 'worship_chat_deleted_bubble.dart';
import 'worship_chat_swipe_reply.dart';
import 'worship_chat_system_message.dart';

/// One message of the list, tinted for a moment when a quote leads to it.
class WorshipChatMessageRow extends StatelessWidget {
  final WorshipChatMessage message;
  final int memberId;
  final bool highlighted;
  final VoidCallback onRetry;
  final VoidCallback onActions;
  final VoidCallback onReply;

  const WorshipChatMessageRow({
    super.key,
    required this.message,
    required this.memberId,
    required this.highlighted,
    required this.onRetry,
    required this.onActions,
    required this.onReply,
  });

  @override
  Widget build(BuildContext context) {
    final m = message;
    if (m.isSystem) return _frame(context, WorshipChatSystemMessage(m.body));
    final mine = m.isMine(memberId);
    final bubble = m.isDeleted
        ? WorshipChatDeletedBubble(message: m, mine: mine)
        : WorshipChatBubble(message: m, mine: mine, onRetry: onRetry);
    if (m.id < 0) return _frame(context, bubble);
    final menu = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onLongPress: onActions,
      onSecondaryTap: onActions,
      child: bubble,
    );
    return _frame(
      context,
      m.isDeleted
          ? menu
          : WorshipChatSwipeReply(
              onReply: onReply,
              child: ChatHoverReact(mine: mine, onReact: onActions, child: menu),
            ),
    );
  }

  Widget _frame(BuildContext context, Widget row) {
    final cs = Theme.of(context).colorScheme;
    final still = MediaQuery.disableAnimationsOf(context);
    return AnimatedContainer(
      duration: still ? Duration.zero : const Duration(milliseconds: 600),
      curve: Curves.easeOut,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
      color: highlighted ? cs.primaryContainer : Colors.transparent,
      child: row,
    );
  }
}
