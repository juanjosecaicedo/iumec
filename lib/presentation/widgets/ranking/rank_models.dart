/// One place of a ranking, the same for the daily challenge (points) and the
/// word search (stars).
class RankEntry {
  final int rank;
  final String name;
  final String initials;
  final String? url;

  /// Under the name: the church or the streak.
  final String? detail;
  final int value;
  final bool isMe;

  const RankEntry({required this.rank, required this.name, required this.initials, this.url, this.detail, required this.value, this.isMe = false});
}

/// How the member's place changed since they last looked.
class RankMove {
  final int from;
  final int to;
  final int gained;

  /// Rising, who they just passed; falling, who passed them.
  final String? other;
  final int behind;

  const RankMove({required this.from, required this.to, this.gained = 0, this.other, this.behind = 0});

  bool get rose => to < from;
  bool get fell => to > from;
  int get places => (from - to).abs();

  /// Rows the member passes one by one; a longer way is not walked.
  int get steps => places > 3 ? 0 : places;

  /// Where [entry] is, in places, when step `k` is at `walked(k)` (0 to 1):
  /// each step is the member trading places with one row.
  double placeOf(RankEntry entry, double Function(int step) walked) {
    final at = entry.rank.toDouble();
    if (steps == 0) return at;
    if (entry.isMe) {
      var moved = 0.0;
      for (var k = 0; k < steps; k++) {
        moved += walked(k);
      }
      return rose ? from - moved : from + moved;
    }
    if (rose && entry.rank > to && entry.rank <= from) return at - 1 + walked(from - entry.rank);
    if (fell && entry.rank < to && entry.rank >= from) return at + 1 - walked(entry.rank - from);
    return at;
  }
}
