import 'package:material_ui/material_ui.dart';
import '../../../../domain/entities/worship_chat_conversation.dart';
import '../../chat/chat_subject_icon.dart';
import '../common/worship_avatar.dart';

/// Icon of the team or the service the chat belongs to; initials otherwise.
class WorshipChatLeading extends StatelessWidget {
  final WorshipChatConversation chat;
  final String name;

  const WorshipChatLeading(this.chat, {super.key, required this.name});

  @override
  Widget build(BuildContext context) {
    final subject = chat.subject;
    if (subject != null && subject.isTeam) {
      return const ChatSubjectIcon(Icons.groups_outlined);
    }
    if (chat.isChannel) return const ChatSubjectIcon(Icons.tag);
    if (subject != null && subject.isPlan) {
      return const ChatSubjectIcon(Icons.calendar_today_outlined);
    }
    return WorshipAvatar(name, size: 44);
  }
}
