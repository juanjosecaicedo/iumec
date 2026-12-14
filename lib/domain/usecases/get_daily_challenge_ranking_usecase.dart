import 'package:injectable/injectable.dart';
import '../entities/daily_challenge_ranking.dart';
import '../repositories/daily_challenge_repository.dart';

@lazySingleton
class GetDailyChallengeRankingUseCase {
  final DailyChallengeRepository _repository;
  const GetDailyChallengeRankingUseCase(this._repository);

  Future<DailyChallengeRanking> call({String period = 'month'}) =>
      _repository.getRanking(period: period);
}

@lazySingleton
class SetDailyChallengeRankingVisibilityUseCase {
  final DailyChallengeRepository _repository;
  const SetDailyChallengeRankingVisibilityUseCase(this._repository);

  Future<bool> call({required bool hidden}) => _repository.setRankingVisibility(hidden: hidden);
}
