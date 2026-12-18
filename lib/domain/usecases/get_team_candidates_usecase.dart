import 'package:injectable/injectable.dart';
import '../entities/channel_people.dart';
import '../entities/chat_people_target.dart';
import '../repositories/team_channel_repository.dart';

@lazySingleton
class GetTeamCandidatesUseCase {
  final TeamChannelRepository _repository;
  const GetTeamCandidatesUseCase(this._repository);

  Future<TeamCandidatesPage> call(
    ChatPeopleTarget target, {
    String search = '',
    int page = 1,
  }) => _repository.getCandidates(target, search: search, page: page);
}
