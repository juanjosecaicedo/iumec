import 'package:injectable/injectable.dart';
import '../../domain/entities/chat_mention.dart';
import '../../domain/entities/chat_reaction.dart';
import '../../domain/entities/worship_chat_conversation.dart';
import '../../domain/entities/worship_chat_message.dart';
import '../../domain/entities/worship_upload.dart';
import '../../domain/repositories/worship_chat_repository.dart';
import '../sources/remote/worship_chat_remote_data_source.dart';

@LazySingleton(as: WorshipChatRepository)
class WorshipChatRepositoryImpl implements WorshipChatRepository {
  final WorshipChatRemoteDataSource _remote;
  const WorshipChatRepositoryImpl(this._remote);

  @override
  Future<List<WorshipChatConversation>> getConversations() =>
      _remote.getConversations();

  @override
  Future<WorshipChatConversation> openSubject(String type, int id) =>
      _remote.openSubject(type, id);

  @override
  Future<WorshipChatMessagesPage> getMessages(
    int conversationId, {
    int? beforeId,
    int perPage = 30,
    int? fromId,
  }) => _remote.getMessages(
    conversationId,
    beforeId: beforeId,
    perPage: perPage,
    fromId: fromId,
  );

  @override
  Future<WorshipChatMessage> sendMessage(
    int conversationId,
    String body, {
    List<WorshipUpload> files = const [],
    int? replyToId,
    int? stickerId,
    List<ChatMention> mentions = const [],
  }) => _remote.sendMessage(
    conversationId,
    body,
    files: files,
    replyToId: replyToId,
    stickerId: stickerId,
    mentions: mentions,
  );

  @override
  Future<WorshipChatMessage> editMessage(
    int conversationId,
    int messageId,
    String body, {
    List<ChatMention>? mentions,
  }) => _remote.editMessage(conversationId, messageId, body, mentions: mentions);

  @override
  Future<List<ChatMention>> mentionable(int conversationId) => _remote.mentionable(conversationId);

  @override
  Future<void> deleteMessage(
    int conversationId,
    int messageId, {
    required bool forEveryone,
  }) => _remote.deleteMessage(
    conversationId,
    messageId,
    forEveryone: forEveryone,
  );

  @override
  Future<void> markRead(int conversationId) => _remote.markRead(conversationId);

  @override
  Future<void> deleteConversation(int conversationId) => _remote.deleteConversation(conversationId);

  @override
  Future<List<ChatReaction>> react(int conversationId, int messageId, String? emoji) =>
      _remote.react(conversationId, messageId, emoji);
}
