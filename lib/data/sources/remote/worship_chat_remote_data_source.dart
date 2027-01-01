import 'package:injectable/injectable.dart';
import '../../../domain/entities/chat_mention.dart';
import '../../models/chat_mention_model.dart';
import '../../../domain/entities/chat_reaction.dart';
import '../../../domain/entities/worship_chat_conversation.dart';
import '../../../domain/entities/worship_chat_message.dart';
import '../../../domain/entities/worship_upload.dart';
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
    int? fromId,
  }) async => WorshipChatMessageModel.page(
    await _api.get(
      'chat/conversations/$conversationId/messages',
      query: {
        'per_page': '$perPage',
        if (beforeId != null) 'before_id': '$beforeId',
        if (fromId != null) 'from_id': '$fromId',
      },
    ),
    perPage,
  );

  Future<WorshipChatMessage> sendMessage(
    int conversationId,
    String body, {
    List<WorshipUpload> files = const [],
    int? replyToId,
    int? stickerId,
    List<ChatMention> mentions = const [],
  }) async {
    final path = 'chat/conversations/$conversationId/messages';
    final reply = {if (replyToId != null) 'reply_to_id': '$replyToId'};
    final tagged = [for (final m in mentions) m.toJson()];
    final taggedFields = {
      for (final (i, m) in mentions.indexed) ...{'mentions[$i][type]': m.type, 'mentions[$i][id]': '${m.id}'},
    };
    final json = stickerId != null
        ? await _api.post(
            path,
            body: {
              'sticker_id': stickerId,
              if (replyToId != null) 'reply_to_id': replyToId,
            },
          )
        : files.isEmpty
        ? await _api.post(
            path,
            body: {'body': body, if (replyToId != null) 'reply_to_id': replyToId, if (tagged.isNotEmpty) 'mentions': tagged},
          )
        : await _api.upload(
            path,
            fields: {if (body.isNotEmpty) 'body': body, ...reply, if (body.isNotEmpty) ...taggedFields},
            files: [for (final f in files) ('attachments[]', f.name, f.bytes)],
          );
    final data = json['data'];
    final message = data is Map<String, dynamic>
        ? WorshipChatMessageModel.tryFromJson(data)
        : null;
    if (message == null) throw StateError('Invalid message response');
    return message;
  }

  /// Only the member's own text messages, for 15 minutes after sending.
  Future<WorshipChatMessage> editMessage(
    int conversationId,
    int messageId,
    String body, {
    List<ChatMention>? mentions,
  }) async {
    final json = await _api.patch(
      'chat/conversations/$conversationId/messages/$messageId',
      body: {'body': body, if (mentions != null) 'mentions': [for (final m in mentions) m.toJson()]},
    );
    final data = json['data'];
    final message = data is Map<String, dynamic>
        ? WorshipChatMessageModel.tryFromJson(data)
        : null;
    if (message == null) throw StateError('Invalid message response');
    return message;
  }

  /// [forEveryone] only works on the member's own messages, for 48 hours.
  Future<void> deleteMessage(
    int conversationId,
    int messageId, {
    required bool forEveryone,
  }) async {
    await _api.delete(
      'chat/conversations/$conversationId/messages/$messageId',
      body: {'for': forEveryone ? 'everyone' : 'me'},
    );
  }

  /// Who can be mentioned with @ in a group or channel.
  Future<List<ChatMention>> mentionable(int conversationId) async {
    final json = await _api.get('chat/conversations/$conversationId/mentionable');
    return ChatMentionModel.list(json['data']);
  }

  Future<void> markRead(int conversationId) async {
    await _api.post('chat/conversations/$conversationId/read');
  }

  Future<void> deleteConversation(int conversationId) async {
    await _api.delete('chat/conversations/$conversationId');
  }

  Future<List<ChatReaction>> react(int conversationId, int messageId, String? emoji) async {
    final path = 'chat/conversations/$conversationId/messages/$messageId/reaction';
    final json = emoji == null
        ? await _api.delete(path)
        : await _api.put(path, body: {'emoji': emoji});
    final data = json['data'];
    return WorshipChatMessageModel.reactions(data is Map ? data['reactions'] : null);
  }
}
