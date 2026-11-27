import '../entities/daily_challenge.dart';
import '../entities/daily_challenge_ranking.dart';
import '../entities/daily_challenge_summary.dart';

abstract class DailyChallengeRepository {
  Future<DailyChallengeToday> getToday();

  Future<DailyChallengeQuestion> getQuestion(int questionId);

  /// Totals, streak and, when the ranking is shown, this month's place.
  Future<DailyChallengeStats> getMyStats();

  Future<DailyChallengeAnswerResult> submitAnswer({
    required int questionId,
    required int optionId,
  });

  Future<DailyChallengeRanking> getRanking({String period = 'month'});

  Future<DailyChallengeHistoryPage> getHistory({int page = 1});
}
