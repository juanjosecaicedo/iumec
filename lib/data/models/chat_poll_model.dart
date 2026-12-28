import '../../domain/entities/chat_poll.dart';

/// Polls and pinned messages as the API and the WebSocket send them.
abstract final class ChatPollModel {
  static ChatPoll? poll(Object? raw) {
    if (raw is! Map) return null;
    final options = raw['options'];
    return ChatPoll(
      id: _int(raw['id']) ?? 0,
      question: '${raw['question'] ?? ''}',
      allowsMultiple: raw['allows_multiple'] == true,
      options: [
        if (options is List)
          for (final o in options.whereType<Map>())
            ChatPollOption(id: _int(o['id']) ?? 0, text: '${o['text'] ?? ''}', votes: _votes(o['votes'])),
      ],
    );
  }

  static List<ChatPollVote> _votes(Object? raw) => [
    if (raw is List)
      for (final v in raw.whereType<Map>())
        ChatPollVote(
          senderType: '${v['type'] ?? 'member'}',
          senderId: _int(v['id']) ?? 0,
          name: '${v['name'] ?? ''}',
          avatarUrl: _text(v['avatar']),
          color: _text(v['color']),
          votedAt: DateTime.tryParse('${v['voted_at'] ?? ''}')?.toLocal(),
        ),
  ];

  static List<ChatPin> pinned(Object? raw) => [
    if (raw is List)
      for (final p in raw.whereType<Map>())
        if (_int(p['id']) != null)
          ChatPin(id: _int(p['id'])!, type: '${p['type'] ?? 'text'}', body: '${p['body'] ?? ''}', senderName: _text(p['sender_name'])),
  ];

  static ChatPins pins(Object? raw) => raw is Map
      ? ChatPins(pinned: pinned(raw['pinned']), canPin: raw['can_pin'] == true)
      : ChatPins.none;

  static int? _int(Object? v) => v is int ? v : int.tryParse('${v ?? ''}');

  static String? _text(Object? v) {
    final s = v?.toString().trim();
    return s == null || s.isEmpty ? null : s;
  }
}
