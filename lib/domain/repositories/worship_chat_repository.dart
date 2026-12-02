import '../entities/worship_chat_conversation.dart';
import '../entities/worship_chat_message.dart';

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
  });

  Future<WorshipChatMessage> sendMessage(int conversationId, String body);

  Future<void> markRead(int conversationId);
}
