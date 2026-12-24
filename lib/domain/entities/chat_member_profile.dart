/// Someone who writes in a chat, as their profile shows them. Never contact
/// details; [lastSeenAt] only between who talk one to one.
class ChatMemberProfile {
  final int id;
  final String name;
  final String? avatarUrl;
  final String? color;
  final String? churchName;
  final List<String> teams;
  final DateTime? lastSeenAt;
  final bool isMe;
  final bool canMessage;

  const ChatMemberProfile({
    required this.id,
    required this.name,
    this.avatarUrl,
    this.color,
    this.churchName,
    this.teams = const [],
    this.lastSeenAt,
    this.isMe = false,
    this.canMessage = false,
  });
}
