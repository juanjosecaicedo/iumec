import 'package:material_ui/material_ui.dart';
import '../../../../domain/entities/worship_chat_message.dart';
import 'worship_chat_bubble.dart';
import 'worship_chat_deleted_bubble.dart';
import 'worship_chat_day_separator.dart';
import 'worship_chat_items.dart';
import 'worship_chat_swipe_reply.dart';
import 'worship_chat_system_message.dart';

class WorshipChatMessageList extends StatefulWidget {
  final List<WorshipChatMessage> messages; // oldest first
  final int memberId;
  final bool loadingOlder;
  final VoidCallback onNearTop;
  final void Function(WorshipChatMessage) onRetry;

  /// Long press or right click on a sent message.
  final void Function(WorshipChatMessage) onActions;

  /// Swipe a message to the right to answer it.
  final void Function(WorshipChatMessage) onReply;

  const WorshipChatMessageList({
    super.key,
    required this.messages,
    required this.memberId,
    required this.loadingOlder,
    required this.onNearTop,
    required this.onRetry,
    required this.onActions,
    required this.onReply,
  });

  @override
  State<WorshipChatMessageList> createState() => _WorshipChatMessageListState();
}

class _WorshipChatMessageListState extends State<WorshipChatMessageList> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.extentAfter < 200) widget.onNearTop();
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = buildWorshipChatItems(widget.messages);
    final extra = widget.loadingOlder ? 1 : 0;
    return ListView.separated(
      controller: _scroll,
      reverse: true,
      padding: const EdgeInsets.all(16),
      itemCount: items.length + extra,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        if (i >= items.length) {
          return const Center(child: CircularProgressIndicator(strokeWidth: 2));
        }
        final item = items[i];
        if (item is DateTime) return WorshipChatDaySeparator(item);
        final m = item as WorshipChatMessage;
        if (m.isSystem) return WorshipChatSystemMessage(m.body);
        final mine = m.isMine(widget.memberId);
        final bubble = m.isDeleted
            ? WorshipChatDeletedBubble(message: m, mine: mine)
            : WorshipChatBubble(
                message: m,
                mine: mine,
                onRetry: () => widget.onRetry(m),
              );
        if (m.id < 0) return bubble;
        final menu = GestureDetector(
          behavior: HitTestBehavior.opaque,
          onLongPress: () => widget.onActions(m),
          onSecondaryTap: () => widget.onActions(m),
          child: bubble,
        );
        if (m.isDeleted) return menu;
        return WorshipChatSwipeReply(onReply: () => widget.onReply(m), child: menu);
      },
    );
  }
}
