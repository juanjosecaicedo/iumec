import 'package:injectable/injectable.dart';
import '../../domain/entities/chat_poll.dart';
import '../../domain/entities/worship_chat_message.dart';
import '../../domain/repositories/chat_polls_repository.dart';
import '../sources/remote/chat_polls_remote_data_source.dart';

@LazySingleton(as: ChatPollsRepository)
class ChatPollsRepositoryImpl implements ChatPollsRepository {
  final ChatPollsRemoteDataSource _remote;
  const ChatPollsRepositoryImpl(this._remote);

  @override
  Future<WorshipChatMessage> createPoll(int conversationId, String question, List<String> options, bool allowsMultiple) =>
      _remote.createPoll(conversationId, question, options, allowsMultiple);

  @override
  Future<ChatPoll> vote(int conversationId, int messageId, List<int> optionIds) =>
      _remote.vote(conversationId, messageId, optionIds);

  @override
  Future<ChatPins> pins(int conversationId) => _remote.pins(conversationId);

  @override
  Future<ChatPins> pin(int conversationId, int messageId, ChatPinDuration? duration) =>
      _remote.pin(conversationId, messageId, duration);
}
