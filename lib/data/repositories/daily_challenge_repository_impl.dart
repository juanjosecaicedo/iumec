import 'package:injectable/injectable.dart';
import '../../domain/entities/daily_challenge.dart';
import '../../domain/entities/daily_challenge_groups.dart';
import '../../domain/entities/daily_challenge_league.dart';
import '../../domain/entities/daily_challenge_progress.dart';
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
    int? optionId,
    List<String>? words,
  }) =>
      _remote.submitAnswer(questionId: questionId, optionId: optionId, words: words);

  @override
  Future<DailyChallengeRanking> getRanking({String period = 'month'}) =>
      _remote.getRanking(period: period);

  @override
  Future<bool> setRankingVisibility({required bool hidden}) => _remote.setRankingVisibility(hidden: hidden);

  @override
  Future<DailyChallengeHistoryPage> getHistory({int page = 1}) =>
      _remote.getHistory(page: page);

  @override
  Future<ChallengeProgress> getProgress() => _remote.getProgress();

  @override
  Future<ChallengeStreakInfo> getStreak({String? month}) => _remote.getStreak(month: month);

  @override
  Future<ChallengeMissions> getMissions() => _remote.getMissions();

  @override
  Future<ChallengeLeague> getLeague() => _remote.getLeague();

  @override
  Future<List<ChallengeBadge>> getBadges() => _remote.getBadges();

  @override
  Future<List<ChallengeGroupCompetition>> getGroups() => _remote.getGroups();
}
