import '../../domain/entities/word_search_ranking.dart';

/// How the member's place changed since they last saw a ranking: what the
/// screen animates. Others are assumed to keep their order, so everyone
/// between the old and the new place moves one row the other way.
class WordSearchRankMotion {
  final int fromRank;
  final int toRank;
  final int starsGained;

  /// Rising: the player just passed. Falling: the player who passed the member.
  final String? otherName;

  /// Falling: by how many stars the other player is ahead.
  final int starsBehind;

  const WordSearchRankMotion({
    required this.fromRank,
    required this.toRank,
    this.starsGained = 0,
    this.otherName,
    this.starsBehind = 0,
  });

  bool get rose => toRank < fromRank;
  bool get fell => toRank > fromRank;
  int get places => (fromRank - toRank).abs();

  /// Too far to slide past every row: the place number rolls instead.
  bool get bigJump => places > 3;

  /// Where a row of the new ranking was before (by rank).
  int fromRankOf(WordSearchRankEntry entry) {
    if (entry.isMe) return fromRank;
    if (rose && entry.rank > toRank && entry.rank <= fromRank) return entry.rank - 1;
    if (fell && entry.rank < toRank && entry.rank >= fromRank) return entry.rank + 1;
    return entry.rank;
  }

  /// The change between the ranking seen last time ([before], from this
  /// device) and [now]; the server's record of the last place wins, as the
  /// member may have looked on another device. Null when nothing moved.
  static WordSearchRankMotion? between(WordSearchLeaderboard? before, WordSearchLeaderboard now) {
    final to = now.me.rank;
    final from = now.me.previousRank ?? before?.me.rank;
    if (to == null || from == null) return null;
    final gained = now.me.stars - (now.me.previousStars ?? before?.me.stars ?? now.me.stars);
    if (from == to && gained <= 0) return null;

    WordSearchRankEntry? at(int rank) {
      for (final e in [...now.around, ...now.podium]) {
        if (e.rank == rank) return e;
      }
      return null;
    }

    final other = to < from ? at(to + 1) : (to > from ? at(to - 1) : null);
    return WordSearchRankMotion(
      fromRank: from,
      toRank: to,
      starsGained: gained > 0 ? gained : 0,
      otherName: other?.name,
      starsBehind: to > from && other != null ? other.stars - now.me.stars : 0,
    );
  }
}
