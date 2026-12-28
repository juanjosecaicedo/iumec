import 'package:injectable/injectable.dart';
import '../../../domain/entities/chat_poll.dart';
import '../../../domain/entities/worship_chat_message.dart';
import '../../models/chat_poll_model.dart';
import '../../models/worship_chat_models.dart';
import 'worship_api.dart';

@lazySingleton
class ChatPollsRemoteDataSource {
  final WorshipApi _api;
  const ChatPollsRemoteDataSource(this._api);

  String _chat(int id) => 'chat/conversations/$id';

  Future<WorshipChatMessage> createPoll(int conversationId, String question, List<String> options, bool allowsMultiple) async {
    final json = await _api.post('${_chat(conversationId)}/polls',
        body: {'question': question, 'options': options, 'allows_multiple': allowsMultiple});
    final data = json['data'];
    final message = data is Map<String, dynamic> ? WorshipChatMessageModel.tryFromJson(data) : null;
    if (message == null) throw StateError('Invalid poll response');
    return message;
  }

  Future<ChatPoll> vote(int conversationId, int messageId, List<int> optionIds) async {
    final json = await _api.put('${_chat(conversationId)}/messages/$messageId/poll/votes', body: {'option_ids': optionIds});
    final data = json['data'];
    final poll = ChatPollModel.poll(data is Map ? data['poll'] : null);
    if (poll == null) throw StateError('Invalid vote response');
    return poll;
  }

  Future<ChatPins> pins(int conversationId) async =>
      ChatPollModel.pins((await _api.get('${_chat(conversationId)}/pins'))['data']);

  Future<ChatPins> pin(int conversationId, int messageId, ChatPinDuration? duration) async {
    final path = '${_chat(conversationId)}/messages/$messageId/pin';
    final json = duration == null ? await _api.delete(path) : await _api.put(path, body: {'duration': duration.api});
    return ChatPollModel.pins(json['data']);
  }
}
