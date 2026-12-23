import '../entities/chat_realtime.dart';

/// Live updates of the chat over a WebSocket. Every stream is empty when the
/// server has no WebSocket; the app then keeps polling.
abstract class ChatRealtimeRepository {
  /// Whether the WebSocket is connected right now.
  bool get isLive;

  /// What happens in one conversation while someone listens.
  Stream<ChatLiveEvent> watchConversation(int conversationId);

  /// Ticks when a message reaches any chat of the member.
  Stream<void> watchInbox(int memberId);

  /// Whether the member [memberId] has the app open now, as it changes. Only
  /// for whoever talks with them one to one; empty with no WebSocket.
  Stream<bool> watchOnline(int memberId);

  /// Keeps the member "online" for their contacts while listened to (the app
  /// is open; the socket closes in the background).
  Stream<void> stayOnline(int memberId);

  /// Tells the others in the conversation that the member writes or stopped.
  void sendTyping(
    int conversationId, {
    required int memberId,
    required String name,
    required bool typing,
  });
}
