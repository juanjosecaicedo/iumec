import '../../domain/entities/daily_verse_engagement.dart';

Map<String, int> _counts(dynamic raw) => raw is Map
    ? raw.map((k, v) => MapEntry(k.toString(), (v as num?)?.toInt() ?? 0))
    : const {};

class DailyVerseEngagementConfigModel {
  static DailyVerseEngagementConfig fromJson(Map<String, dynamic>? json) {
    if (json == null) return const DailyVerseEngagementConfig();
    return DailyVerseEngagementConfig(
      reactionsEnabled: json['reactions_enabled'] as bool? ?? false,
      reactionsAllowAnonymous: json['reactions_allow_anonymous'] as bool? ?? false,
      commentsEnabled: json['comments_enabled'] as bool? ?? false,
      commentsAllowAnonymous: json['comments_allow_anonymous'] as bool? ?? false,
      commentsMaxLength: (json['comments_max_length'] as num?)?.toInt() ?? 500,
    );
  }

  static Map<String, dynamic> toJson(DailyVerseEngagementConfig c) => {
        'reactions_enabled': c.reactionsEnabled,
        'reactions_allow_anonymous': c.reactionsAllowAnonymous,
        'comments_enabled': c.commentsEnabled,
        'comments_allow_anonymous': c.commentsAllowAnonymous,
        'comments_max_length': c.commentsMaxLength,
      };
}

class DailyVerseEngagementSummaryModel {
  static DailyVerseEngagementSummary fromJson(Map<String, dynamic> json) {
    final reactions = _counts(json['reactions']);
    return DailyVerseEngagementSummary(
      reactions: reactions,
      reactionsTotal: (json['reactions_total'] as num?)?.toInt() ??
          reactions.values.fold<int>(0, (a, b) => a + b),
      commentsCount: (json['comments_count'] as num?)?.toInt() ?? 0,
      sharesCount: (json['shares_count'] as num?)?.toInt() ?? 0,
      myReaction: json['my_reaction'] as String?,
    );
  }

  static Map<String, dynamic> toJson(DailyVerseEngagementSummary s) => {
        'reactions': s.reactions,
        'reactions_total': s.reactionsTotal,
        'comments_count': s.commentsCount,
        'shares_count': s.sharesCount,
        'my_reaction': s.myReaction,
      };
}

class DailyVerseCommentModel {
  static DailyVerseComment fromJson(Map<String, dynamic> json) {
    final attrs = (json['attributes'] as Map<String, dynamic>?) ?? json;
    final authorData = attrs['author'] ?? json['author'];
    final author = authorData is Map<String, dynamic>
        ? authorData
        : const <String, dynamic>{};
    final isAnonymous = attrs['is_anonymous'] as bool? ?? false;
    return DailyVerseComment(
      id: int.tryParse('${json['id']}') ?? 0,
      authorName: attrs['author_name'] as String? ?? '',
      avatarUrl: isAnonymous
          ? null
          : attrs['author_avatar_url'] as String? ?? attrs['avatar_url'] as String? ?? author['avatar_url'] as String?,
      avatarColor: isAnonymous
          ? null
          : attrs['author_avatar_color'] as String? ??
                attrs['avatar_color'] as String? ??
                author['avatar_color'] as String?,
      isAnonymous: isAnonymous,
      body: attrs['body'] as String? ?? '',
      isMine: attrs['is_mine'] as bool? ?? false,
      createdAt: DateTime.tryParse(attrs['created_at'] as String? ?? '')?.toLocal(),
    );
  }

  static DailyVerseCommentPage pageFromJson(Map<String, dynamic> json) {
    final meta = (json['meta'] as Map<String, dynamic>?) ?? const {};
    final data = json['data'] is List ? json['data'] as List : const [];
    return DailyVerseCommentPage(
      items: data.whereType<Map<String, dynamic>>().map(fromJson).toList(),
      currentPage: (meta['current_page'] as num?)?.toInt() ?? 1,
      lastPage: (meta['last_page'] as num?)?.toInt() ?? 1,
      commentsEnabled: meta['comments_enabled'] as bool? ?? true,
    );
  }
}

/// Shared helper for reaction maps in other models.
Map<String, int> parseReactionCounts(dynamic raw) => _counts(raw);
