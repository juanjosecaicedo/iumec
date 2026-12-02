import 'package:injectable/injectable.dart';
import '../entities/worship_chat_message.dart';
import '../repositories/worship_chat_repository.dart';

@lazySingleton
class SendWorshipChatMessageUseCase {
  final WorshipChatRepository _repository;
  const SendWorshipChatMessageUseCase(this._repository);

  Future<WorshipChatMessage> call(int conversationId, String body) =>
      _repository.sendMessage(conversationId, body);
}
