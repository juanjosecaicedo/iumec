import 'worship_chat_message.dart';

/// What a conversation is about, with the line shown under its title.
class WorshipChatSubject {
  final String type;
  final int id;
  final WorshipChatSubjectMeta? meta;

  const WorshipChatSubject({required this.type, required this.id, this.meta});

  bool get isPlan => type == 'worship_plan';
  bool get isTeam => type == 'team';
}

/// How many people are in it; for a service, also when it starts.
class WorshipChatSubjectMeta {
  final DateTime? startsAt;
  final int peopleCount;
  final String? churchName;

  const WorshipChatSubjectMeta({
    this.startsAt,
    required this.peopleCount,
    this.churchName,
  });

  WorshipChatSubjectMeta withPeople(int? count) => WorshipChatSubjectMeta(
    startsAt: startsAt,
    peopleCount: count ?? peopleCount,
    churchName: churchName,
  );
}

class WorshipChatConversation {
  final int id;
  final String? name;
  final int unreadCount;
  final DateTime? lastMessageAt;
  final WorshipChatMessage? latestMessage;
  final WorshipChatSubject? subject;

  /// The member's own role in the chat ("Líder"); null if none.
  final String? viewerLabel;

  const WorshipChatConversation({
    required this.id,
    required this.name,
    required this.unreadCount,
    required this.lastMessageAt,
    required this.latestMessage,
    this.subject,
    this.viewerLabel,
  });

  bool get isTeam => subject?.isTeam ?? false;
}
