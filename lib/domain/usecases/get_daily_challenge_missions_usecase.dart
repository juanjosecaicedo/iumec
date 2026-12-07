import 'package:injectable/injectable.dart';
import '../entities/daily_challenge_progress.dart';
import '../repositories/daily_challenge_repository.dart';

@lazySingleton
class GetDailyChallengeMissionsUseCase {
  final DailyChallengeRepository _repository;
  const GetDailyChallengeMissionsUseCase(this._repository);

  Future<ChallengeMissions> call() => _repository.getMissions();
}
