import 'package:injectable/injectable.dart';
import '../repositories/member_chat_repository.dart';

@lazySingleton
class DeleteMemberChannelUseCase {
  final MemberChatRepository _repository;
  const DeleteMemberChannelUseCase(this._repository);

  Future<void> call(int conversationId) =>
      _repository.deleteChannel(conversationId);
}
