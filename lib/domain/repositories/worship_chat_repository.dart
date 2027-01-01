import '../entities/chat_reaction.dart';
import '../entities/worship_chat_conversation.dart';
import '../entities/worship_chat_message.dart';
import '../entities/worship_upload.dart';

abstract class WorshipChatRepository {
  Future<List<WorshipChatConversation>> getConversations();

  Future<WorshipChatConversation> openSubject(
    String subjectType,
    int subjectId,
  );

  Future<WorshipChatMessagesPage> getMessages(
    int conversationId, {
    int? beforeId,
    int perPage = 30,
    int? fromId,
  });

  /// [replyToId] quotes an earlier message of the same conversation.
  /// [stickerId] sends that sticker alone, with no text or files.
  Future<WorshipChatMessage> sendMessage(
    int conversationId,
    String body, {
    List<WorshipUpload> files = const [],
    int? replyToId,
    int? stickerId,
  });

  /// Changes the text of the member's own message; returns it as saved.
  Future<WorshipChatMessage> editMessage(
    int conversationId,
    int messageId,
    String body,
  );

  Future<void> deleteMessage(
    int conversationId,
    int messageId, {
    required bool forEveryone,
  });

  Future<void> markRead(int conversationId);

  /// Deletes the whole chat only for the member (it comes back with a new message).
  Future<void> deleteConversation(int conversationId);

  /// Puts, changes or (with a null [emoji]) takes back the member's reaction.
  /// Returns how the message's reactions stand now.
  Future<List<ChatReaction>> react(int conversationId, int messageId, String? emoji);
}
