import '../../domain/entities/daily_challenge_ranking.dart';

/// How the member's place in the daily challenge ranking changed since they
/// last saw it (on any device): what the screen animates. Others are assumed
/// to keep their order, so everyone between the old and the new place moves
/// one row the other way.
class ChallengeRankMotion {
  final int fromRank;
  final int toRank;
  final int pointsGained;

  /// Rising: the member just passed. Falling: the member who passed them.
  final String? otherName;

  /// Falling: by how many points the other member is ahead.
  final int pointsBehind;

  const ChallengeRankMotion({
    required this.fromRank,
    required this.toRank,
    this.pointsGained = 0,
    this.otherName,
    this.pointsBehind = 0,
  });

  bool get rose => toRank < fromRank;
  bool get fell => toRank > fromRank;
  int get places => (fromRank - toRank).abs();

  /// Too far to slide past every row: the place number rolls instead.
  bool get bigJump => places > 3;

  /// Where a row of the new ranking was before (by rank).
  int fromRankOf(DailyChallengeRankingEntry entry) {
    if (entry.isMe) return fromRank;
    if (rose && entry.rank > toRank && entry.rank <= fromRank) return entry.rank - 1;
    if (fell && entry.rank < toRank && entry.rank >= fromRank) return entry.rank + 1;
    return entry.rank;
  }

  /// The change the server reports for [ranking]; null when nothing moved.
  static ChallengeRankMotion? of(DailyChallengeRanking ranking) {
    final to = ranking.mine?.rank;
    final from = ranking.previousRank;
    if (to == null || from == null || ranking.hidden) return null;
    final points = ranking.mine!.points;
    final gained = points - (ranking.previousPoints ?? points);
    if (from == to && gained <= 0) return null;

    DailyChallengeRankingEntry? at(int rank) =>
        [...ranking.around, ...ranking.podium].where((e) => e.rank == rank).firstOrNull;

    final other = to < from ? at(to + 1) : (to > from ? at(to - 1) : null);
    return ChallengeRankMotion(
      fromRank: from,
      toRank: to,
      pointsGained: gained > 0 ? gained : 0,
      otherName: other?.displayName,
      pointsBehind: to > from && other != null ? other.points - points : 0,
    );
  }
}
