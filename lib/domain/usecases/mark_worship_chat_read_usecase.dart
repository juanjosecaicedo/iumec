import 'package:injectable/injectable.dart';

import '../repositories/worship_chat_repository.dart';

@lazySingleton
class MarkWorshipChatReadUseCase {
  final WorshipChatRepository _repository;
  const MarkWorshipChatReadUseCase(this._repository);

  Future<void> call(int conversationId) => _repository.markRead(conversationId);
}
