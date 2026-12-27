class ChallengeLeagueRow {
  final int rank;
  final String displayName;
  final String? churchName;
  final int points;

  /// 'promote', 'demote' or null.
  final String? zone;
  final bool isMe;

  /// Null for members who hide from the ranking, or with no picture.
  final String? avatarUrl;

  const ChallengeLeagueRow({
    required this.rank,
    required this.displayName,
    this.churchName,
    required this.points,
    this.zone,
    required this.isMe,
    this.avatarUrl,
  });
}

/// Last week's outcome, shown once on the result screen.
class ChallengeLeagueOutcome {
  final DateTime weekStart;
  final DateTime weekEnd;

  /// 'promoted', 'stayed' or 'demoted'.
  final String result;
  final String fromDivision;
  final String toDivision;

  /// Positions of both divisions (1–6), for their emblems; null from older servers.
  final int? fromLevel;
  final int? toLevel;
  final int? position;
  final int membersCount;
  final int points;
  final int daysAnswered;

  const ChallengeLeagueOutcome({
    required this.weekStart,
    required this.weekEnd,
    required this.result,
    required this.fromDivision,
    required this.toDivision,
    this.fromLevel,
    this.toLevel,
    this.position,
    this.membersCount = 0,
    this.points = 0,
    this.daysAnswered = 0,
  });
}

class ChallengeLeague {
  final bool enabled;
  final bool joined;
  final int division;
  final String divisionName;
  final List<String> divisions;
  final int promote;
  final int demote;
  final DateTime? endsAt;
  final int? rank;
  final int total;
  final String? zone;
  final List<ChallengeLeagueRow> rows;
  final ChallengeLeagueOutcome? previous;

  const ChallengeLeague({
    this.enabled = false,
    this.joined = false,
    this.division = 1,
    this.divisionName = '',
    this.divisions = const [],
    this.promote = 0,
    this.demote = 0,
    this.endsAt,
    this.rank,
    this.total = 0,
    this.zone,
    this.rows = const [],
    this.previous,
  });
}

class ChallengeBadge {
  final String badge;
  final String name;
  final String description;
  final int level;
  final int maxLevel;
  final int value;
  final int? nextThreshold;
  final DateTime? earnedAt;

  const ChallengeBadge({
    required this.badge,
    required this.name,
    required this.description,
    required this.level,
    required this.maxLevel,
    required this.value,
    this.nextThreshold,
    this.earnedAt,
  });

  bool get earned => level > 0;
  double get ratio => nextThreshold == null ? 1 : (value / nextThreshold!).clamp(0, 1).toDouble();
}

class ChallengeBadgesSummary {
  final bool enabled;
  final int earned;
  final int total;

  /// Key of the badge closest to its next level, for its drawing.
  final String? nextBadge;
  final String? nextName;
  final int? nextLevel;
  final int? nextRemaining;

  const ChallengeBadgesSummary({
    this.enabled = false,
    this.earned = 0,
    this.total = 0,
    this.nextBadge,
    this.nextName,
    this.nextLevel,
    this.nextRemaining,
  });
}
