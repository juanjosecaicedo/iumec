import '../../../../domain/entities/word_search_ranking.dart';
import '../../../providers/word_search_rank_motion.dart';
import '../../ranking/rank_models.dart';

/// A place of the word search for the shared ranking; the church shows only
/// when every church is compared.
RankEntry wsRankEntry(WordSearchRankEntry e, {required bool showChurch}) => RankEntry(
      rank: e.rank,
      name: e.name,
      initials: e.initials,
      url: e.avatarUrl,
      detail: showChurch ? e.church : null,
      value: e.stars,
      isMe: e.isMe,
    );

RankMove? wsRankMove(WordSearchRankMotion? m) =>
    m == null ? null : RankMove(from: m.fromRank, to: m.toRank, gained: m.starsGained, other: m.otherName, behind: m.starsBehind);
