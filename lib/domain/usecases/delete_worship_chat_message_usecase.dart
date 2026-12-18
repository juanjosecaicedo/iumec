import 'package:injectable/injectable.dart';
import '../repositories/worship_chat_repository.dart';

@lazySingleton
class DeleteWorshipChatMessageUseCase {
  final WorshipChatRepository _repository;
  const DeleteWorshipChatMessageUseCase(this._repository);

  Future<void> call(
    int conversationId,
    int messageId, {
    required bool forEveryone,
  }) => _repository.deleteMessage(
    conversationId,
    messageId,
    forEveryone: forEveryone,
  );
}
