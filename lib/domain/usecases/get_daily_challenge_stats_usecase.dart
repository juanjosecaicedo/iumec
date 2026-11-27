import 'package:injectable/injectable.dart';
import '../entities/daily_challenge_summary.dart';
import '../repositories/daily_challenge_repository.dart';

@lazySingleton
class GetDailyChallengeStatsUseCase {
  final DailyChallengeRepository _repository;
  const GetDailyChallengeStatsUseCase(this._repository);

  Future<DailyChallengeStats> call() => _repository.getMyStats();
}
