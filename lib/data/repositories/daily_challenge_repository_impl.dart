import 'package:injectable/injectable.dart';
import '../../domain/entities/daily_challenge.dart';
import '../../domain/entities/daily_challenge_ranking.dart';
import '../../domain/entities/daily_challenge_summary.dart';
import '../../domain/repositories/daily_challenge_repository.dart';
import '../sources/remote/daily_challenge_remote_data_source.dart';

@LazySingleton(as: DailyChallengeRepository)
class DailyChallengeRepositoryImpl implements DailyChallengeRepository {
  final DailyChallengeRemoteDataSource _remote;
  const DailyChallengeRepositoryImpl(this._remote);

  @override
  Future<DailyChallengeToday> getToday() => _remote.getToday();

  @override
  Future<DailyChallengeQuestion> getQuestion(int questionId) =>
      _remote.getQuestion(questionId);

  @override
  Future<DailyChallengeStats> getMyStats() => _remote.getMyStats();

  @override
  Future<DailyChallengeAnswerResult> submitAnswer({
    required int questionId,
    required int optionId,
  }) =>
      _remote.submitAnswer(questionId: questionId, optionId: optionId);

  @override
  Future<DailyChallengeRanking> getRanking({String period = 'month'}) =>
      _remote.getRanking(period: period);

  @override
  Future<DailyChallengeHistoryPage> getHistory({int page = 1}) =>
      _remote.getHistory(page: page);
}
