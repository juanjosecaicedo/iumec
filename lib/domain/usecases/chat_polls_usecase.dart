import 'package:injectable/injectable.dart';
import '../entities/chat_poll.dart';
import '../entities/worship_chat_message.dart';
import '../repositories/chat_polls_repository.dart';

/// Polls and pinned messages of a chat: send, vote, read and pin.
@lazySingleton
class ChatPollsUseCase {
  final ChatPollsRepository _repository;
  const ChatPollsUseCase(this._repository);

  Future<WorshipChatMessage> create(int conversationId, String question, List<String> options, bool allowsMultiple) =>
      _repository.createPoll(conversationId, question, options, allowsMultiple);

  Future<ChatPoll> vote(int conversationId, int messageId, List<int> optionIds) =>
      _repository.vote(conversationId, messageId, optionIds);

  Future<ChatPins> pins(int conversationId) => _repository.pins(conversationId);

  Future<ChatPins> pin(int conversationId, int messageId, ChatPinDuration? duration) =>
      _repository.pin(conversationId, messageId, duration);
}
