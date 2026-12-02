import 'package:injectable/injectable.dart';
import '../entities/worship_chat_conversation.dart';
import '../repositories/worship_chat_repository.dart';

@lazySingleton
class OpenWorshipChatSubjectUseCase {
  final WorshipChatRepository _repository;
  const OpenWorshipChatSubjectUseCase(this._repository);

  Future<WorshipChatConversation> call(String subjectType, int subjectId) =>
      _repository.openSubject(subjectType, subjectId);
}
