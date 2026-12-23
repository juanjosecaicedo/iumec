import 'dart:async';
import '../di/injection.dart';
import 'push_notification_service.dart';

/// The tag of a chat's notification (the server sends the same one), or null
/// for other pushes.
String? chatNotificationTag(Map<String, dynamic> data) =>
    data['type'] == 'chat_message' && data['conversation_id'] != null
    ? 'chat-${data['conversation_id']}'
    : null;

/// The chat on screen, so its own pushes are not shown as a notification.
abstract final class OpenChat {
  static int? current;

  /// The push is about the chat the member is looking at.
  static bool isShowing(Map<String, dynamic> data) =>
      data['type'] == 'chat_message' &&
      current != null &&
      '${data['conversation_id']}' == '$current';
}

/// Calls [onPush] with the conversation of each chat push that arrives while
/// the app is open. Null where there is no push service (tests).
StreamSubscription<Map<String, dynamic>>? listenChatPushes(
  void Function(int? conversationId) onPush,
) {
  if (!sl.isRegistered<PushNotificationService>()) return null;
  return sl<PushNotificationService>().onMessageReceived
      .where((data) => data['type'] == 'chat_message')
      .listen((data) => onPush(int.tryParse('${data['conversation_id']}')));
}

/// While a chat is on screen: marks it as the open one and refreshes it when
/// its push arrives.
class OpenChatWatch {
  final int conversationId;
  StreamSubscription<Map<String, dynamic>>? _pushes;

  OpenChatWatch(this.conversationId, void Function() onPush) {
    OpenChat.current = conversationId;
    // What it said is on screen now: its notification goes, as in WhatsApp.
    if (sl.isRegistered<PushNotificationService>()) {
      sl<PushNotificationService>().clearChat(conversationId);
    }
    _pushes = listenChatPushes((id) {
      if (id == conversationId) onPush();
    });
  }

  void dispose() {
    _pushes?.cancel();
    if (OpenChat.current == conversationId) OpenChat.current = null;
  }
}
