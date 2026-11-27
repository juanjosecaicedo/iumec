import 'package:injectable/injectable.dart';
import '../entities/daily_challenge_summary.dart';
import '../repositories/daily_challenge_repository.dart';

@lazySingleton
class GetDailyChallengeTodayUseCase {
  final DailyChallengeRepository _repository;
  const GetDailyChallengeTodayUseCase(this._repository);

  Future<DailyChallengeToday> call() => _repository.getToday();
}
