/// Which stars count: those won since Monday, or every star.
enum WordSearchRankPeriod { week, all }

/// Who is compared: the member's church, or every church.
enum WordSearchRankScope { church, all }

/// One player in a ranking. Other members show by first name and initial.
class WordSearchRankEntry {
  final int memberId;
  final int rank;
  final String name;
  final String initials;
  final String? church;
  final int stars;
  final bool isMe;

  /// The player's photo or pack avatar, or null to show initials.
  final String? avatarUrl;

  const WordSearchRankEntry({
    required this.memberId,
    required this.rank,
    required this.name,
    required this.initials,
    this.church,
    required this.stars,
    required this.isMe,
    this.avatarUrl,
  });
}

/// The member's place now and the one they saw last time (on any device).
class WordSearchRankMe {
  /// Null while the member has no stars in this ranking.
  final int? rank;
  final int stars;
  final int? previousRank;
  final int? previousStars;

  const WordSearchRankMe({this.rank, required this.stars, this.previousRank, this.previousStars});
}

/// A ranking as the member sees it: the podium and the players around them.
class WordSearchLeaderboard {
  final WordSearchRankPeriod period;
  final WordSearchRankScope scope;
  final int players;
  final DateTime? resetsAt;
  final int totalStars;

  /// The member chose not to appear in the rankings.
  final bool hidden;
  final WordSearchRankMe me;
  final List<WordSearchRankEntry> podium;
  final List<WordSearchRankEntry> around;

  const WordSearchLeaderboard({
    required this.period,
    required this.scope,
    required this.players,
    this.resetsAt,
    required this.totalStars,
    this.hidden = false,
    required this.me,
    required this.podium,
    required this.around,
  });
}

/// The member's place this week in their church, shown after a level.
class WordSearchRankPlace {
  final int rank;
  final int? previousRank;

  const WordSearchRankPlace({required this.rank, this.previousRank});

  /// Places moved since the ranking was last opened: positive is up.
  int get moved => previousRank == null ? 0 : previousRank! - rank;
}
