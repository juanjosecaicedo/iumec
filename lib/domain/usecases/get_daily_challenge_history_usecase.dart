import 'package:injectable/injectable.dart';
import '../entities/daily_challenge_ranking.dart';
import '../repositories/daily_challenge_repository.dart';

@lazySingleton
class GetDailyChallengeHistoryUseCase {
  final DailyChallengeRepository _repository;
  const GetDailyChallengeHistoryUseCase(this._repository);

  Future<DailyChallengeHistoryPage> call({int page = 1}) =>
      _repository.getHistory(page: page);
}
