import 'package:injectable/injectable.dart';
import '../entities/channel_people.dart';
import '../repositories/team_channel_repository.dart';

@lazySingleton
class GetTeamCandidatesUseCase {
  final TeamChannelRepository _repository;
  const GetTeamCandidatesUseCase(this._repository);

  Future<TeamCandidatesPage> call(
    int teamId, {
    String search = '',
    int page = 1,
  }) => _repository.getCandidates(teamId, search: search, page: page);
}
