import 'package:injectable/injectable.dart';
import '../entities/worship_chat_conversation.dart';
import '../repositories/worship_chat_repository.dart';

@lazySingleton
class GetWorshipChatsUseCase {
  final WorshipChatRepository _repository;
  const GetWorshipChatsUseCase(this._repository);

  Future<List<WorshipChatConversation>> call() =>
      _repository.getConversations();
}
