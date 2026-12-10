import 'daily_challenge.dart';

class DailyChallengeRankingEntry {
  final int rank;
  final String displayName;
  final int points;
  final int correctCount;
  final int currentStreak;
  final bool isMe;

  /// Only in the ranking of the whole network.
  final String? churchName;

  const DailyChallengeRankingEntry({
    required this.rank,
    required this.displayName,
    required this.points,
    this.correctCount = 0,
    this.currentStreak = 0,
    this.isMe = false,
    this.churchName,
  });
}

class DailyChallengeRanking {
  /// 'week', 'month' or 'all'.
  final String period;
  final List<DailyChallengeRankingEntry> entries;
  final DailyChallengeRankingEntry? me;
  final String? churchName;

  /// Members of every church in the network, not only the member's church.
  final bool isNetwork;

  const DailyChallengeRanking({
    required this.period,
    required this.entries,
    this.me,
    this.churchName,
    this.isNetwork = false,
  });
}

/// One earlier day and its questions, for review and practice.
class DailyChallengeHistoryDay {
  final DateTime date;
  final List<DailyChallengeQuestion> questions;

  const DailyChallengeHistoryDay({required this.date, required this.questions});
}

class DailyChallengeHistoryPage {
  final List<DailyChallengeHistoryDay> days;
  final int page;
  final bool hasMore;

  const DailyChallengeHistoryPage({
    required this.days,
    required this.page,
    required this.hasMore,
  });
}
