import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/domain/entities/word_search_ranking.dart';
import 'package:iumec/presentation/providers/word_search_rank_motion.dart';

WordSearchRankEntry _e(int rank, String name, int stars, {bool me = false}) =>
    WordSearchRankEntry(memberId: rank, rank: rank, name: name, initials: name[0], stars: stars, isMe: me);

WordSearchLeaderboard _board(int? rank, int stars, List<WordSearchRankEntry> around, {int? previousRank, int? previousStars}) =>
    WordSearchLeaderboard(
      period: WordSearchRankPeriod.week,
      scope: WordSearchRankScope.church,
      players: 20,
      totalStars: stars,
      me: WordSearchRankMe(rank: rank, stars: stars, previousRank: previousRank, previousStars: previousStars),
      podium: const [],
      around: around,
    );

void main() {
  final rows = [_e(11, 'Carmen', 25), _e(12, 'Tú', 24, me: true), _e(13, 'Ana', 23), _e(14, 'Luis', 21)];

  test('moving up: passed players slide one row down and the one just passed is named', () {
    final m = WordSearchRankMotion.between(null, _board(12, 24, rows, previousRank: 14, previousStars: 18))!;
    expect(m.rose, isTrue);
    expect(m.places, 2);
    expect(m.starsGained, 6);
    expect(m.otherName, 'Ana');
    expect(m.fromRankOf(rows[1]), 14);
    expect(m.fromRankOf(rows[2]), 12);
    expect(m.fromRankOf(rows[3]), 13);
    expect(m.fromRankOf(rows[0]), 11);
  });

  test('moving down names who passed the member and by how many stars', () {
    final m = WordSearchRankMotion.between(_board(11, 24, rows), _board(12, 24, rows))!;
    expect(m.fell, isTrue);
    expect(m.otherName, 'Carmen');
    expect(m.starsBehind, 1);
    expect(m.fromRankOf(rows[0]), 12);
  });

  test('a far jump rolls the number instead of sliding, and no change means no motion', () {
    expect(WordSearchRankMotion.between(null, _board(12, 24, rows, previousRank: 90))!.bigJump, isTrue);
    expect(WordSearchRankMotion.between(_board(12, 24, rows), _board(12, 24, rows)), isNull);
  });
}
