import 'package:injectable/injectable.dart';
import '../../../domain/entities/worship_chat_conversation.dart';
import '../../../domain/entities/worship_chat_message.dart';
import '../../models/worship_chat_models.dart';
import 'worship_api.dart';

@lazySingleton
class WorshipChatRemoteDataSource {
  final WorshipApi _api;
  const WorshipChatRemoteDataSource(this._api);

  Future<List<WorshipChatConversation>> getConversations() async =>
      WorshipChatConversationModel.list(await _api.get('chat/conversations'));

  Future<WorshipChatConversation> openSubject(String type, int id) async =>
      WorshipChatConversationModel.fromJson(
        await _api.post(
          'chat/conversations/subject',
          body: {'subject_type': type, 'subject_id': id},
        ),
      );

  Future<WorshipChatMessagesPage> getMessages(
    int conversationId, {
    int? beforeId,
    int perPage = 30,
  }) async => WorshipChatMessageModel.page(
    await _api.get(
      'chat/conversations/$conversationId/messages',
      query: {
        'per_page': '$perPage',
        if (beforeId != null) 'before_id': '$beforeId',
      },
    ),
    perPage,
  );

  Future<WorshipChatMessage> sendMessage(
    int conversationId,
    String body,
  ) async {
    final json = await _api.post(
      'chat/conversations/$conversationId/messages',
      body: {'body': body},
    );
    final data = json['data'];
    final message = data is Map<String, dynamic>
        ? WorshipChatMessageModel.tryFromJson(data)
        : null;
    if (message == null) throw StateError('Invalid message response');
    return message;
  }

  Future<void> markRead(int conversationId) async {
    await _api.post('chat/conversations/$conversationId/read');
  }
}
