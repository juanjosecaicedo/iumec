import 'package:injectable/injectable.dart';
import '../repositories/worship_chat_repository.dart';

/// Deletes a whole chat, only for the member: its messages so far go away
/// for them and it leaves their list until someone writes again.
@lazySingleton
class DeleteWorshipChatUseCase {
  final WorshipChatRepository _repository;
  const DeleteWorshipChatUseCase(this._repository);

  Future<void> call(int conversationId) => _repository.deleteConversation(conversationId);
}
