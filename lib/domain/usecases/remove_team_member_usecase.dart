import 'package:injectable/injectable.dart';
import '../entities/chat_people_target.dart';
import '../repositories/team_channel_repository.dart';

@lazySingleton
class RemoveTeamMemberUseCase {
  final TeamChannelRepository _repository;
  const RemoveTeamMemberUseCase(this._repository);

  Future<void> call(ChatPeopleTarget target, int memberId) =>
      _repository.removeMember(target, memberId);
}
