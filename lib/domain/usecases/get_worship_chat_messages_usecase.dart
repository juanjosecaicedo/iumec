import 'package:injectable/injectable.dart';
import '../entities/worship_chat_message.dart';
import '../repositories/worship_chat_repository.dart';

@lazySingleton
class GetWorshipChatMessagesUseCase {
  final WorshipChatRepository _repository;
  const GetWorshipChatMessagesUseCase(this._repository);

  Future<WorshipChatMessagesPage> call(int conversationId, {int? beforeId}) =>
      _repository.getMessages(conversationId, beforeId: beforeId);
}
