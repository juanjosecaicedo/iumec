import 'package:material_ui/material_ui.dart';
import '../../../../core/utils/color_utils.dart';
import '../../../../domain/entities/worship_chat_conversation.dart';
import '../../chat/chat_subject_icon.dart';
import '../common/worship_avatar.dart';

/// Icon of the team or the service the chat belongs to; otherwise initials,
/// in the other person's color in a one-to-one chat.
class WorshipChatLeading extends StatelessWidget {
  final WorshipChatConversation chat;
  final String name;

  const WorshipChatLeading(this.chat, {super.key, required this.name});

  @override
  Widget build(BuildContext context) {
    final subject = chat.subject;
    final photo = chat.photoUrl;
    final color = chat.avatarColor;
    final tint = color == null ? null : parseHexColor(color);
    if (photo != null) return WorshipAvatar(name, size: 44, avatarUrl: photo, color: tint, ring: true);
    if (subject != null && subject.isTeam) {
      return const ChatSubjectIcon(Icons.groups_outlined);
    }
    if (chat.isChannel) return const ChatSubjectIcon(Icons.tag);
    if (subject != null && subject.isPlan) {
      return const ChatSubjectIcon(Icons.calendar_today_outlined);
    }
    return WorshipAvatar(name, size: 44, color: tint, avatarUrl: chat.avatarUrl, ring: true);
  }
}
