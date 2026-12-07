import 'package:injectable/injectable.dart';
import '../entities/daily_challenge_league.dart';
import '../repositories/daily_challenge_repository.dart';

@lazySingleton
class GetDailyChallengeLeagueUseCase {
  final DailyChallengeRepository _repository;
  const GetDailyChallengeLeagueUseCase(this._repository);

  Future<ChallengeLeague> call() => _repository.getLeague();
}
