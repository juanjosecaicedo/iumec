import 'worship_chat_message.dart';

/// What a conversation is about, with the line shown under its title.
class WorshipChatSubject {
  final String type;
  final int id;
  final WorshipChatSubjectMeta? meta;

  const WorshipChatSubject({required this.type, required this.id, this.meta});

  bool get isPlan => type == 'worship_plan';
}

/// For a service: when it starts and how many people are scheduled.
class WorshipChatSubjectMeta {
  final DateTime startsAt;
  final int peopleCount;

  const WorshipChatSubjectMeta({
    required this.startsAt,
    required this.peopleCount,
  });
}

class WorshipChatConversation {
  final int id;
  final String? name;
  final int unreadCount;
  final DateTime? lastMessageAt;
  final WorshipChatMessage? latestMessage;
  final WorshipChatSubject? subject;

  const WorshipChatConversation({
    required this.id,
    required this.name,
    required this.unreadCount,
    required this.lastMessageAt,
    required this.latestMessage,
    this.subject,
  });
}
