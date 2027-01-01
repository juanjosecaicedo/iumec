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

  /// Unread messages that mention the member: an @ in the list, as in WhatsApp.
  final int unreadMentions;
  final DateTime? lastMessageAt;
  final WorshipChatMessage? latestMessage;
  final WorshipChatSubject? subject;

  /// The member's own role in the chat ("Líder"); null if none.
  final String? viewerLabel;

  /// "subject", "member_direct" or "channel".
  final String type;

  /// The team a channel belongs to, whose people are its people.
  final int? teamId;

  /// The member may rename the channel and choose its people.
  final bool canManage;

  /// The other member's own color in a one-to-one chat ("#3B82F6"), or null.
  final String? avatarColor;

  /// The other member of a one to one chat, and when they last had the app open.
  final int? otherMemberId;
  final DateTime? otherLastSeenAt;

  /// The other member's photo or pack avatar in a one-to-one chat, or the
  /// group's photo; null shows initials or an icon.
  final String? avatarUrl;

  /// The group's own photo; null when it has none or it is one to one.
  final String? photoUrl;

  /// Whoever manages the group may put, change or remove its photo.
  final bool canChangePhoto;

  const WorshipChatConversation({
    required this.id,
    required this.name,
    required this.unreadCount,
    this.unreadMentions = 0,
    required this.lastMessageAt,
    required this.latestMessage,
    this.subject,
    this.viewerLabel,
    this.type = 'subject',
    this.teamId,
    this.canManage = false,
    this.avatarColor,
    this.otherMemberId,
    this.otherLastSeenAt,
    this.avatarUrl,
    this.photoUrl,
    this.canChangePhoto = false,
  });

  bool get isChannel => type == 'channel';
  bool get isMemberDirect => type == 'member_direct';

  bool get isTeam => subject?.isTeam ?? false;
}
