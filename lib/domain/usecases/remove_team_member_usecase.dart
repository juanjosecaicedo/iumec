import 'package:injectable/injectable.dart';
import '../repositories/team_channel_repository.dart';

@lazySingleton
class RemoveTeamMemberUseCase {
  final TeamChannelRepository _repository;
  const RemoveTeamMemberUseCase(this._repository);

  Future<void> call(int teamId, int memberId) =>
      _repository.removeMember(teamId, memberId);
}
