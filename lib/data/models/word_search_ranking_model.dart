import '../../domain/entities/word_search_ranking.dart';

/// Reads and writes rankings: from the API and to the local cache.
abstract final class WordSearchRankingModel {
  static WordSearchLeaderboard fromJson(Map<String, dynamic> json) {
    final me = (json['me'] as Map?)?.cast<String, dynamic>() ?? const {};
    return WordSearchLeaderboard(
      period: WordSearchRankPeriod.values.byName(json['period'] as String? ?? 'week'),
      scope: WordSearchRankScope.values.byName(json['scope'] as String? ?? 'church'),
      players: (json['players'] as num?)?.toInt() ?? 0,
      resetsAt: DateTime.tryParse(json['resets_at'] as String? ?? '')?.toLocal(),
      totalStars: (json['total_stars'] as num?)?.toInt() ?? 0,
      hidden: json['hidden'] == true,
      me: WordSearchRankMe(
        rank: (me['rank'] as num?)?.toInt(),
        stars: (me['stars'] as num?)?.toInt() ?? 0,
        previousRank: (me['previous_rank'] as num?)?.toInt(),
        previousStars: (me['previous_stars'] as num?)?.toInt(),
      ),
      podium: _entries(json['podium']),
      around: _entries(json['around']),
    );
  }

  static Map<String, dynamic> toJson(WordSearchLeaderboard board) => {
        'period': board.period.name,
        'scope': board.scope.name,
        'players': board.players,
        'resets_at': board.resetsAt?.toUtc().toIso8601String(),
        'total_stars': board.totalStars,
        'hidden': board.hidden,
        'me': {'rank': board.me.rank, 'stars': board.me.stars},
        'podium': board.podium.map(_entryJson).toList(),
        'around': board.around.map(_entryJson).toList(),
      };

  static WordSearchRankPlace? place(Object? raw) {
    if (raw is! Map || raw['rank'] is! num) return null;
    return WordSearchRankPlace(rank: (raw['rank'] as num).toInt(), previousRank: (raw['previous_rank'] as num?)?.toInt());
  }

  static List<WordSearchRankEntry> _entries(Object? raw) => [
        for (final item in (raw as List?) ?? const [])
          if (item is Map)
            WordSearchRankEntry(
              memberId: (item['member_id'] as num).toInt(),
              rank: (item['rank'] as num).toInt(),
              name: item['name'] as String? ?? '',
              initials: item['initials'] as String? ?? '?',
              church: item['church'] as String?,
              stars: (item['stars'] as num?)?.toInt() ?? 0,
              isMe: item['is_me'] == true,
              avatarUrl: item['avatar_url'] as String?,
            ),
      ];

  static Map<String, dynamic> _entryJson(WordSearchRankEntry e) => {
        'member_id': e.memberId,
        'rank': e.rank,
        'name': e.name,
        'initials': e.initials,
        'church': e.church,
        'stars': e.stars,
        'is_me': e.isMe,
        'avatar_url': e.avatarUrl,
      };
}
