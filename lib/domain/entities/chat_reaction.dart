/// One person's emoji on a message: staff of the panel ("user") or a member.
class ChatReaction {
  final String emoji;
  final String senderType;
  final int senderId;
  final String name;
  final String? avatarUrl;
  final String? color;

  const ChatReaction({
    required this.emoji,
    required this.senderType,
    required this.senderId,
    required this.name,
    this.avatarUrl,
    this.color,
  });

  bool isBy(int memberId) => senderType == 'member' && senderId == memberId;

  /// Who reacted, the same for staff and members.
  String get who => '$senderType$senderId';
}

/// The reactions of one emoji, the most used first.
class ChatReactionGroup {
  final String emoji;
  final List<ChatReaction> people;

  const ChatReactionGroup(this.emoji, this.people);

  int get count => people.length;
}

/// Groups by emoji, the most used first.
List<ChatReactionGroup> groupChatReactions(List<ChatReaction> reactions) {
  final groups = <String, List<ChatReaction>>{};
  for (final r in reactions) {
    groups.putIfAbsent(r.emoji, () => []).add(r);
  }
  final list = [for (final e in groups.entries) ChatReactionGroup(e.key, e.value)];
  list.sort((a, b) => b.count.compareTo(a.count));
  return list;
}

/// The 6 quick reactions, as in WhatsApp.
const quickChatReactions = ['❤️', '😂', '😮', '😢', '🙏', '👍'];
