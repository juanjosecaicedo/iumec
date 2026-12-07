import 'package:injectable/injectable.dart';
import '../entities/daily_challenge_groups.dart';
import '../repositories/daily_challenge_repository.dart';

@lazySingleton
class GetDailyChallengeProgressUseCase {
  final DailyChallengeRepository _repository;
  const GetDailyChallengeProgressUseCase(this._repository);

  Future<ChallengeProgress> call() => _repository.getProgress();
}
