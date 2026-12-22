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

  /// The member's photo or pack avatar, or null to show initials.
  final String? avatarUrl;

  String get initials {
    final parts = displayName.split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }

  const DailyChallengeRankingEntry({
    required this.rank,
    required this.displayName,
    required this.points,
    this.correctCount = 0,
    this.currentStreak = 0,
    this.isMe = false,
    this.churchName,
    this.avatarUrl,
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

  /// Members in the ranking.
  final int players;

  /// The member chose not to appear: the ranking is the one everyone else sees.
  final bool hidden;
  final DateTime? resetsAt;

  /// The place and points the member saw last time (on any device); null on
  /// the first visit of the period.
  final int? previousRank;
  final int? previousPoints;

  /// The first three, and up to 20 members with the member near the middle.
  final List<DailyChallengeRankingEntry> podium;
  final List<DailyChallengeRankingEntry> around;

  const DailyChallengeRanking({
    required this.period,
    required this.entries,
    this.me,
    this.churchName,
    this.isNetwork = false,
    this.players = 0,
    this.hidden = false,
    this.resetsAt,
    this.previousRank,
    this.previousPoints,
    this.podium = const [],
    this.around = const [],
  });

  /// The member's own row in the ranking shown (null when hidden or without points).
  DailyChallengeRankingEntry? get mine => around.where((e) => e.isMe).firstOrNull;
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
