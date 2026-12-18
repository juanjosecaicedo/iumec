import 'package:injectable/injectable.dart';
import '../../domain/entities/channel_people.dart';
import '../../domain/entities/chat_people_target.dart';
import '../../domain/repositories/team_channel_repository.dart';
import '../sources/remote/team_channel_remote_data_source.dart';

@LazySingleton(as: TeamChannelRepository)
class TeamChannelRepositoryImpl implements TeamChannelRepository {
  final TeamChannelRemoteDataSource _remote;
  const TeamChannelRepositoryImpl(this._remote);

  @override
  Future<ChannelPeople> getPeople(int conversationId) =>
      _remote.getPeople(conversationId);

  @override
  Future<TeamCandidatesPage> getCandidates(
    ChatPeopleTarget target, {
    String search = '',
    int page = 1,
  }) => _remote.getCandidates(target, search: search, page: page);

  @override
  Future<List<ChannelPerson>> addMembers(
    ChatPeopleTarget target,
    List<int> memberIds,
  ) => _remote.addMembers(target, memberIds);

  @override
  Future<void> removeMember(ChatPeopleTarget target, int memberId) =>
      _remote.removeMember(target, memberId);
}
