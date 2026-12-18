import 'package:material_ui/material_ui.dart';
import '../../../../domain/entities/worship_chat_message.dart';
import '../common/worship_avatar.dart';
import 'worship_chat_bubble_box.dart';
import 'worship_chat_bubble_footer.dart';
import 'worship_chat_sender_label.dart';

class WorshipChatBubble extends StatelessWidget {
  final WorshipChatMessage message;
  final bool mine;
  final VoidCallback? onRetry;

  const WorshipChatBubble({
    super.key,
    required this.message,
    required this.mine,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final failed = message.status == WorshipChatMessageStatus.failed;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.84,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (!mine) ...[
              WorshipAvatar(message.senderName, size: 28),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Column(
                crossAxisAlignment: mine
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                children: [
                  if (!mine)
                    WorshipChatSender(
                      name: message.senderName,
                      label: message.senderLabel,
                    ),
                  WorshipChatBubbleBox(message: message, mine: mine),
                  WorshipChatBubbleFooter(
                    message: message,
                    failed: failed,
                    onRetry: onRetry,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
