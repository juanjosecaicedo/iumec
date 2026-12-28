import 'dart:async';
import 'package:injectable/injectable.dart';
import '../../domain/entities/chat_realtime.dart';
import '../../domain/repositories/chat_realtime_repository.dart';
import '../models/worship_chat_models.dart';
import '../sources/remote/chat_realtime_remote_data_source.dart';
import '../models/chat_poll_model.dart';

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

  /// The conversation's events. Meanwhile the app also sits in its viewers'
  /// presence channel, so its member gets no push for it, as in WhatsApp.
  @override
  Stream<ChatLiveEvent> watchConversation(int conversationId) {
    late final StreamController<ChatLiveEvent> out;
    StreamSubscription<Object?>? events, viewers;
    out = StreamController<ChatLiveEvent>(
      onListen: () {
        viewers = _remote.presence('chat.viewers.$conversationId').listen(
          (_) {},
          onError: (_) {},
        );
        events = _remote
            .channel('chat.conversation.$conversationId')
            .map<ChatLiveEvent?>((m) {
              if (m.event == 'client-typing') return _typing(m.data);
              if (m.event == 'message.reacted') return _reacted(m.data);
              if (m.event == 'message.poll') return _poll(m.data);
              if (m.event == 'pins.changed') return _pins(m.data);
              return _changes.contains(m.event) ? const ChatChanged() : null;
            })
            .where((e) => e != null)
            .cast<ChatLiveEvent>()
            .listen(out.add, onError: out.addError);
      },
      onCancel: () async {
        await events?.cancel();
        await viewers?.cancel();
      },
    );
    return out.stream;
  }

  @override
  Stream<bool> watchOnline(int memberId) {
    final me = '$memberId';
    return _remote
        .presence('member.online.$memberId')
        .map<bool?>((m) {
          final data = m.data is Map ? m.data as Map : const {};
          switch (m.event) {
            case 'pusher_internal:subscription_succeeded':
              final presence = data['presence'];
              final ids = presence is Map ? presence['ids'] : null;
              return ids is List && ids.map((id) => '$id').contains(me);
            case 'pusher_internal:member_added':
              return '${data['user_id']}' == me ? true : null;
            case 'pusher_internal:member_removed':
              return '${data['user_id']}' == me ? false : null;
          }
          return null;
        })
        .where((online) => online != null)
        .cast<bool>()
        .distinct();
  }

  @override
  Stream<void> stayOnline(int memberId) =>
      _remote.presence('member.online.$memberId').map((_) {});

  ChatReacted? _reacted(Object? data) {
    if (data is! Map) return null;
    final id = data['id'];
    final messageId = id is int ? id : int.tryParse('${id ?? ''}');
    if (messageId == null) return null;
    return ChatReacted(messageId, WorshipChatMessageModel.reactions(data['reactions']));
  }

  ChatPollChanged? _poll(Object? data) {
    if (data is! Map) return null;
    final id = data['id'];
    final messageId = id is int ? id : int.tryParse('${id ?? ''}');
    final poll = ChatPollModel.poll(data['poll']);
    return messageId == null || poll == null ? null : ChatPollChanged(messageId, poll);
  }

  ChatPinsChanged? _pins(Object? data) =>
      data is Map ? ChatPinsChanged(ChatPollModel.pinned(data['pinned'])) : null;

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
