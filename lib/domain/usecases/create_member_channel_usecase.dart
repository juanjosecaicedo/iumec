import 'package:injectable/injectable.dart';
import '../entities/worship_chat_conversation.dart';
import '../repositories/member_chat_repository.dart';

@lazySingleton
class CreateMemberChannelUseCase {
  final MemberChatRepository _repository;
  const CreateMemberChannelUseCase(this._repository);

  Future<WorshipChatConversation> call(
    String name, {
    int? teamId,
    List<int> memberIds = const [],
  }) => _repository.createChannel(name, teamId: teamId, memberIds: memberIds);
}
