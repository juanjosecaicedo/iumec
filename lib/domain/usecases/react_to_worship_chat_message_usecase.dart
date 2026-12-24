import 'package:injectable/injectable.dart';
import '../entities/chat_reaction.dart';
import '../repositories/worship_chat_repository.dart';

/// One emoji per person and message; a null [emoji] takes it back.
@lazySingleton
class ReactToWorshipChatMessageUseCase {
  final WorshipChatRepository _repository;
  const ReactToWorshipChatMessageUseCase(this._repository);

  Future<List<ChatReaction>> call(int conversationId, int messageId, String? emoji) =>
      _repository.react(conversationId, messageId, emoji);
}
