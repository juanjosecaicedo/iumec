import 'package:material_ui/material_ui.dart';
import '../../../../core/utils/color_utils.dart';
import '../../../../domain/entities/worship_chat_message.dart';
import '../common/worship_avatar.dart';
import 'reactions/chat_bubble_reactions.dart';
import 'worship_chat_bubble_box.dart';
import 'worship_chat_bubble_footer.dart';
import 'worship_chat_profile_tap.dart';
import 'worship_chat_sender_label.dart';

/// One message. Others' messages carry the sender's avatar, in the sender's
/// color, level with the bottom of the bubble; name above, time below.
class WorshipChatBubble extends StatelessWidget {
  static const _avatar = 34.0;
  static const _gap = 8.0;

  final WorshipChatMessage message;
  final bool mine;
  final VoidCallback? onRetry;

  const WorshipChatBubble({
    super.key,
    required this.message,
    required this.mine,
    this.onRetry,
  });

  int? get _memberId =>
      message.senderType == 'member' ? message.senderId : null;

  @override
  Widget build(BuildContext context) {
    final failed = message.status == WorshipChatMessageStatus.failed;
    final color = message.senderColor;
    const indent = EdgeInsets.only(left: _avatar + _gap);
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.84,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: mine
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            if (!mine)
              Padding(
                padding: indent,
                child: WorshipChatProfileTap(
                  memberId: _memberId,
                  name: message.senderName,
                  child: WorshipChatSender(
                    name: message.senderName,
                    label: message.senderLabel,
                  ),
                ),
              ),
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (!mine) ...[
                  WorshipChatProfileTap(
                    memberId: _memberId,
                    name: message.senderName,
                    child: WorshipAvatar(
                      message.senderName,
                      size: _avatar,
                      color: color == null ? null : parseHexColor(color),
                      avatarUrl: message.senderAvatarUrl, ring: true,
                    ),
                  ),
                  const SizedBox(width: _gap),
                ],
                Flexible(
                  child: ChatBubbleReactions(
                    message: message,
                    mine: mine,
                    child: WorshipChatBubbleBox(message: message, mine: mine),
                  ),
                ),
              ],
            ),
            Padding(
              padding: mine ? EdgeInsets.zero : indent,
              child: WorshipChatBubbleFooter(
                message: message,
                failed: failed,
                onRetry: onRetry,
                mine: mine,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
