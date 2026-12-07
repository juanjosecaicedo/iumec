import 'package:injectable/injectable.dart';
import '../entities/daily_challenge_league.dart';
import '../repositories/daily_challenge_repository.dart';

@lazySingleton
class GetDailyChallengeBadgesUseCase {
  final DailyChallengeRepository _repository;
  const GetDailyChallengeBadgesUseCase(this._repository);

  Future<List<ChallengeBadge>> call() => _repository.getBadges();
}
