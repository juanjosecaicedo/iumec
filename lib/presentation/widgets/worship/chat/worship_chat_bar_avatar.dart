import 'package:material_ui/material_ui.dart';
import '../../../../domain/entities/worship_chat_conversation.dart';
import '../common/worship_avatar.dart';
import 'worship_chat_leading.dart';

/// The chat's photo, icon or initials beside its name in the top bar, the
/// same one the chats list shows, a little smaller.
class WorshipChatBarAvatar extends StatelessWidget {
  static const size = 38.0;

  final WorshipChatConversation? chat;
  final String name;

  const WorshipChatBarAvatar({super.key, this.chat, required this.name});

  @override
  Widget build(BuildContext context) {
    final chat = this.chat;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: FittedBox(
          child: chat == null
              ? WorshipAvatar(name, size: 44)
              : WorshipChatLeading(chat, name: name),
        ),
      ),
    );
  }
}
