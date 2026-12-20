import 'chat_realtime.dart';

/// What the system lets members do among themselves in the chat.
class MemberChatSettings {
  final bool directMessages;
  final bool channels;
  final bool crossChurch;

  /// Where to open the chat's WebSocket; null when the server has none.
  final ChatRealtimeConfig? realtime;

  const MemberChatSettings({
    this.directMessages = false,
    this.channels = false,
    this.crossChurch = false,
    this.realtime,
  });

  bool get canStartChats => directMessages || channels;
}
