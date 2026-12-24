import 'package:material_ui/material_ui.dart';
import '../../../../domain/entities/worship_chat_message.dart';
import 'worship_chat_day_separator.dart';
import 'worship_chat_items.dart';
import 'worship_chat_jump_host.dart';
import 'worship_chat_message_row.dart';
import 'worship_chat_scope.dart';
import 'worship_chat_to_bottom.dart';

class WorshipChatMessageList extends StatefulWidget {
  final List<WorshipChatMessage> messages; // oldest first
  final int memberId;
  final bool loadingOlder;
  final VoidCallback onNearTop;
  final void Function(WorshipChatMessage) onRetry;
  final void Function(WorshipChatMessage) onActions; // long press or right click
  final void Function(WorshipChatMessage) onReply; // swipe to the right
  /// Brings a quoted message that is not loaded; returns whether it is there.
  final Future<bool> Function(int id)? onLoadUntil;
  final ValueChanged<int>? onOpenProfile;
  final ValueChanged<WorshipChatMessage>? onShowReactions;

  const WorshipChatMessageList({
    super.key,
    required this.messages,
    required this.memberId,
    required this.loadingOlder,
    required this.onNearTop,
    required this.onRetry,
    required this.onActions,
    required this.onReply,
    this.onLoadUntil,
    this.onOpenProfile,
    this.onShowReactions,
  });

  @override
  State<WorshipChatMessageList> createState() => _WorshipChatMessageListState();
}

class _WorshipChatMessageListState extends State<WorshipChatMessageList>
    with WorshipChatJumpHost {
  @override
  void initState() {
    super.initState();
    scroll.addListener(() {
      if (scroll.position.extentAfter < 200) widget.onNearTop();
    });
  }

  @override
  void dispose() {
    disposeJumps();
    super.dispose();
  }

  Widget _item(BuildContext context, Object item) {
    if (item is DateTime) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: WorshipChatDaySeparator(item),
      );
    }
    final m = item as WorshipChatMessage;
    return WorshipChatMessageRow(
      key: m.id > 0 ? jumper.keyFor(m.id) : null,
      message: m,
      memberId: widget.memberId,
      highlighted: highlighted == m.id,
      onRetry: () => widget.onRetry(m),
      onActions: () => widget.onActions(m),
      onReply: () => widget.onReply(m),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = buildWorshipChatItems(widget.messages);
    jumper.keep(widget.messages.map((m) => m.id));
    return WorshipChatScope(
      onJumpTo: jumpTo,
      onOpenProfile: widget.onOpenProfile,
      onShowReactions: widget.onShowReactions,
      memberId: widget.memberId,
      child: Stack(children: [
        ListView.separated(
          controller: scroll,
          reverse: true,
          padding: const EdgeInsets.symmetric(vertical: 16),
          itemCount: items.length + (widget.loadingOlder ? 1 : 0),
          separatorBuilder: (_, _) => const SizedBox(height: 6),
          itemBuilder: (context, i) => i >= items.length
              ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
              : _item(context, items[i]),
        ),
        WorshipChatToBottom(scroll: scroll),
      ]),
    );
  }
}
