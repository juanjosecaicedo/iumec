import 'package:injectable/injectable.dart';
import '../entities/worship_chat_conversation.dart';
import '../repositories/member_chat_repository.dart';

@lazySingleton
class StartMemberDirectUseCase {
  final MemberChatRepository _repository;
  const StartMemberDirectUseCase(this._repository);

  Future<WorshipChatConversation> call(int memberId) =>
      _repository.startDirect(memberId);
}
