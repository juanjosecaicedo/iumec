import 'package:injectable/injectable.dart';
import '../entities/worship_chat_message.dart';
import '../repositories/worship_chat_repository.dart';

@lazySingleton
class EditWorshipChatMessageUseCase {
  final WorshipChatRepository _repository;
  const EditWorshipChatMessageUseCase(this._repository);

  Future<WorshipChatMessage> call(
    int conversationId,
    int messageId,
    String body,
  ) => _repository.editMessage(conversationId, messageId, body);
}
