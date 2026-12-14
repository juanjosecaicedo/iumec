import '../entities/daily_challenge.dart';
import '../entities/daily_challenge_groups.dart';
import '../entities/daily_challenge_league.dart';
import '../entities/daily_challenge_progress.dart';
import '../entities/daily_challenge_ranking.dart';
import '../entities/daily_challenge_summary.dart';

abstract class DailyChallengeRepository {
  Future<DailyChallengeToday> getToday();

  Future<DailyChallengeQuestion> getQuestion(int questionId);

  /// Totals, streak and, when the ranking is shown, this month's place.
  Future<DailyChallengeStats> getMyStats();

  /// [optionId] answers a multiple-choice question; [words] (one per blank,
  /// in reading order) answers a passage.
  Future<DailyChallengeAnswerResult> submitAnswer({
    required int questionId,
    int? optionId,
    List<String>? words,
  });

  Future<DailyChallengeRanking> getRanking({String period = 'month'});

  /// Shows or hides the member in the ranking; returns whether they are hidden.
  Future<bool> setRankingVisibility({required bool hidden});

  Future<DailyChallengeHistoryPage> getHistory({int page = 1});

  /// Streak, missions, league, cell and badges for the hub.
  Future<ChallengeProgress> getProgress();

  /// The streak calendar of [month] ('YYYY-MM'), this month when null.
  Future<ChallengeStreakInfo> getStreak({String? month});

  Future<ChallengeMissions> getMissions();

  Future<ChallengeLeague> getLeague();

  Future<List<ChallengeBadge>> getBadges();

  Future<List<ChallengeGroupCompetition>> getGroups();
}
