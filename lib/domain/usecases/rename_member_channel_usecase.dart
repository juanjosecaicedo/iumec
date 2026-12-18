import 'package:injectable/injectable.dart';
import '../repositories/member_chat_repository.dart';

@lazySingleton
class RenameMemberChannelUseCase {
  final MemberChatRepository _repository;
  const RenameMemberChannelUseCase(this._repository);

  Future<void> call(int conversationId, String name) =>
      _repository.renameChannel(conversationId, name);
}
