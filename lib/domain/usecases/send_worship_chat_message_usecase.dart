import 'package:injectable/injectable.dart';
import '../entities/chat_mention.dart';
import '../entities/worship_chat_message.dart';
import '../entities/worship_upload.dart';
import '../repositories/worship_chat_repository.dart';

@lazySingleton
class SendWorshipChatMessageUseCase {
  final WorshipChatRepository _repository;
  const SendWorshipChatMessageUseCase(this._repository);

  Future<WorshipChatMessage> call(
    int conversationId,
    String body, {
    List<WorshipUpload> files = const [],
    int? replyToId,
    int? stickerId,
    List<ChatMention> mentions = const [],
  }) => _repository.sendMessage(
    conversationId,
    body,
    files: files,
    replyToId: replyToId,
    stickerId: stickerId,
    mentions: mentions,
  );

  /// Who can be mentioned with @ in the chat (empty in a chat between two).
  Future<List<ChatMention>> mentionable(int conversationId) => _repository.mentionable(conversationId);
}
