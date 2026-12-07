import 'package:injectable/injectable.dart';
import '../entities/daily_challenge_progress.dart';
import '../repositories/daily_challenge_repository.dart';

@lazySingleton
class GetDailyChallengeStreakUseCase {
  final DailyChallengeRepository _repository;
  const GetDailyChallengeStreakUseCase(this._repository);

  Future<ChallengeStreakInfo> call({String? month}) => _repository.getStreak(month: month);
}
