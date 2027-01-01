import '../../domain/entities/chat_mention.dart';

/// Reads the mentions of a message and the people who can be mentioned.
abstract final class ChatMentionModel {
  static List<ChatMention> list(Object? raw) => [
    if (raw is List)
      for (final item in raw)
        if (_one(item) case final mention?) mention,
  ];

  static ChatMention? _one(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id'] is int ? raw['id'] as int : int.tryParse('${raw['id'] ?? ''}');
    final name = raw['name'];
    if (id == null || name is! String || name.isEmpty) return null;
    final avatar = raw['avatar'];
    final color = raw['color'];
    return ChatMention(
      type: switch (raw['type']) { 'user' => 'user', 'all' => 'all', _ => 'member' },
      id: id,
      name: name,
      avatarUrl: avatar is String && avatar.isNotEmpty ? avatar : null,
      color: color is String && color.isNotEmpty ? color : null,
    );
  }
}
