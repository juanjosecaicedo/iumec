import 'package:injectable/injectable.dart';
import '../entities/daily_challenge_groups.dart';
import '../repositories/daily_challenge_repository.dart';

@lazySingleton
class GetDailyChallengeGroupsUseCase {
  final DailyChallengeRepository _repository;
  const GetDailyChallengeGroupsUseCase(this._repository);

  Future<List<ChallengeGroupCompetition>> call() => _repository.getGroups();
}
