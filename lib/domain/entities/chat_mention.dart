/// Someone mentioned with @ in a group message, as in WhatsApp; also who can
/// be picked from the list that opens on typing @.
class ChatMention {
  /// `member`, `user` (staff), or `all`: @todos, the whole group, as in
  /// WhatsApp (only the group's leaders get it).
  final String type;
  final int id;
  final String name;
  final String? avatarUrl;
  final String? color;

  const ChatMention({required this.type, required this.id, required this.name, this.avatarUrl, this.color});

  /// What the API needs to save the mention.
  Map<String, Object> toJson() => {'type': type, 'id': id};

  bool get isEveryone => type == 'all';

  bool same(ChatMention other) => type == other.type && id == other.id;
}

/// The mentions whose «@Name» is still in [body], once each: deleting the
/// name from the text drops the mention, as in WhatsApp.
List<ChatMention> keptChatMentions(String body, List<ChatMention> mentions) {
  final kept = <ChatMention>[];
  for (final m in mentions) {
    if (body.contains('@${m.name}') && !kept.any(m.same)) kept.add(m);
  }
  return kept;
}
