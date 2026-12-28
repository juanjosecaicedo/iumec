import '../entities/chat_poll.dart';
import '../entities/worship_chat_message.dart';

/// Polls and pinned messages of a chat.
abstract class ChatPollsRepository {
  Future<WorshipChatMessage> createPoll(int conversationId, String question, List<String> options, bool allowsMultiple);

  /// The chosen options replace the member's earlier vote; none takes it back.
  Future<ChatPoll> vote(int conversationId, int messageId, List<int> optionIds);

  Future<ChatPins> pins(int conversationId);

  /// Pins for [duration], or unpins when it is null.
  Future<ChatPins> pin(int conversationId, int messageId, ChatPinDuration? duration);
}
