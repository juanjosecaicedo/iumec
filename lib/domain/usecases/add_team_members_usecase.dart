import 'package:injectable/injectable.dart';
import '../entities/channel_people.dart';
import '../entities/chat_people_target.dart';
import '../repositories/team_channel_repository.dart';

@lazySingleton
class AddTeamMembersUseCase {
  final TeamChannelRepository _repository;
  const AddTeamMembersUseCase(this._repository);

  Future<List<ChannelPerson>> call(
    ChatPeopleTarget target,
    List<int> memberIds,
  ) => _repository.addMembers(target, memberIds);
}
