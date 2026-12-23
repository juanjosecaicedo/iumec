import 'package:injectable/injectable.dart';
import '../../domain/entities/chat_realtime.dart';
import '../../domain/repositories/chat_realtime_repository.dart';
import '../sources/remote/chat_realtime_remote_data_source.dart';

/// Laravel's chat events and the typing whispers of the panel and of the app.
/// A (re)subscription counts as a change too: it catches up on whatever came
/// while the socket was down, so no timer has to poll.
const _changes = {
  'pusher_internal:subscription_succeeded',
  'message.sent',
  'message.read',
  'message.edited',
  'message.deleted',
  r'App\Events\ChatMessageSent',
  r'App\Events\ChatMessageRead',
  r'App\Events\ChatMessageDeleted',
  r'App\Events\ChatMessageEdited',
};

@LazySingleton(as: ChatRealtimeRepository)
class ChatRealtimeRepositoryImpl implements ChatRealtimeRepository {
  final ChatRealtimeRemoteDataSource _remote;
  const ChatRealtimeRepositoryImpl(this._remote);

  @override
  bool get isLive => _remote.isLive;

  @override
  Stream<ChatLiveEvent> watchConversation(int conversationId) => _remote
      .channel('chat.conversation.$conversationId')
      .map<ChatLiveEvent?>((m) {
        if (m.event == 'client-typing') return _typing(m.data);
        return _changes.contains(m.event) ? const ChatChanged() : null;
      })
      .where((e) => e != null)
      .cast<ChatLiveEvent>();

  ChatTyping? _typing(Object? data) {
    if (data is! Map) return null;
    int? id(Object? v) => v is int ? v : int.tryParse('${v ?? ''}');
    final name = data['name'];
    final memberId = id(data['memberId']);
    final userId = id(data['userId']);
    if (memberId == null && userId == null) return null;
    return ChatTyping(
      memberId: memberId,
      userId: memberId == null ? userId : null,
      name: name is String && name.trim().isNotEmpty ? name.trim() : null,
      typing: data['isTyping'] == true,
    );
  }

  @override
  Stream<void> watchInbox(int memberId) => _remote
      .channel('members.$memberId')
      .where((m) => _changes.contains(m.event))
      .map((_) {});

  @override
  void sendTyping(
    int conversationId, {
    required int memberId,
    required String name,
    required bool typing,
  }) => _remote.whisper('chat.conversation.$conversationId', 'typing', {
    'memberId': memberId,
    'name': name,
    'isTyping': typing,
  });
}
