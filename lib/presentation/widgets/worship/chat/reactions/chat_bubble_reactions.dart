import 'package:material_ui/material_ui.dart';
import '../../../../../domain/entities/worship_chat_message.dart';
import '../worship_chat_scope.dart';
import 'chat_reaction_chips.dart';

/// The bubble with its reactions over its bottom edge, as in WhatsApp: the
/// pill overlaps the bubble by about half its height, near the side the
/// bubble starts from, and stays fully tappable.
class ChatBubbleReactions extends StatelessWidget {
  static const overlap = 16.0;

  final WorshipChatMessage message;
  final bool mine;
  final Widget child;

  const ChatBubbleReactions({
    super.key,
    required this.message,
    required this.mine,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    if (message.reactions.isEmpty) return child;
    final inset = mine
        ? const EdgeInsets.only(right: 10)
        : const EdgeInsets.only(left: 10);
    return Stack(
      alignment: mine ? Alignment.bottomRight : Alignment.bottomLeft,
      children: [
        Padding(padding: const EdgeInsets.only(bottom: overlap), child: child),
        Padding(
          padding: inset,
          child: ChatReactionChips(
            message: message,
            memberId: WorshipChatScope.maybeOf(context)?.memberId,
          ),
        ),
      ],
    );
  }
}
