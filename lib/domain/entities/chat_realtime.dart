import 'chat_poll.dart';
import 'chat_reaction.dart';

/// Where the app opens its WebSocket (Reverb, Pusher protocol). The key is public.
class ChatRealtimeConfig {
  final String key;
  final String host;
  final int port;
  final bool secure;

  const ChatRealtimeConfig({
    required this.key,
    required this.host,
    required this.port,
    required this.secure,
  });

  Uri get uri => Uri(
    scheme: secure ? 'wss' : 'ws',
    host: host,
    port: port,
    path: '/app/$key',
    queryParameters: const {
      'protocol': '7',
      'client': 'dart',
      'version': '1.0.0',
      'flash': 'false',
    },
  );
}

/// Something that happened in a conversation while it is open.
sealed class ChatLiveEvent {
  const ChatLiveEvent();
}

/// A message arrived, was read or was deleted: the conversation should refresh.
class ChatChanged extends ChatLiveEvent {
  const ChatChanged();
}

/// Someone started or stopped writing. Staff of the panel have [userId], members
/// of the app [memberId]; [name] may be missing.
class ChatTyping extends ChatLiveEvent {
  final int? memberId;
  final int? userId;
  final String? name;
  final bool typing;

  const ChatTyping({this.memberId, this.userId, this.name, required this.typing});

  /// Tells apart everyone who writes, staff and members alike.
  String get who => memberId != null ? 'm$memberId' : 'u${userId ?? 0}';
}

/// Someone reacted to a message: how its reactions stand now.
class ChatReacted extends ChatLiveEvent {
  final int messageId;
  final List<ChatReaction> reactions;

  const ChatReacted(this.messageId, this.reactions);
}

/// The votes of a poll changed.
class ChatPollChanged extends ChatLiveEvent {
  final int messageId;
  final ChatPoll poll;
  const ChatPollChanged(this.messageId, this.poll);
}

/// The pinned messages of the chat changed.
class ChatPinsChanged extends ChatLiveEvent {
  final List<ChatPin> pinned;
  const ChatPinsChanged(this.pinned);
}
