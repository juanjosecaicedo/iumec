import 'package:injectable/injectable.dart';
import '../entities/channel_people.dart';
import '../repositories/team_channel_repository.dart';

@lazySingleton
class AddTeamMembersUseCase {
  final TeamChannelRepository _repository;
  const AddTeamMembersUseCase(this._repository);

  Future<List<ChannelPerson>> call(int teamId, List<int> memberIds) =>
      _repository.addMembers(teamId, memberIds);
}
