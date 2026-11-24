import '../../domain/entities/my_daily_verse.dart';
import 'daily_verse_engagement_model.dart';
import 'daily_verse_model.dart';

int _int(dynamic v) => (v as num?)?.toInt() ?? 0;

class MyDailyVerseModel {
  static MyDailyVerse fromJson(Map<String, dynamic> json) {
    final attrs = (json['attributes'] as Map<String, dynamic>?) ?? json;
    final stats = attrs['stats'];
    final verse = DailyVerseModel.fromJson(json);
    return MyDailyVerse(
      verse: verse,
      status: attrs['status'] as String? ?? '',
      statusLabel: attrs['status_label'] as String? ?? '',
      isPublished: attrs['is_published'] as bool? ?? false,
      hasSummary: attrs['has_summary'] as bool? ?? verse.hasSummary,
      stats: stats is Map<String, dynamic> ? _stats(stats) : null,
    );
  }

  static MyDailyVerseStats _stats(Map<String, dynamic> s) => MyDailyVerseStats(
        uniqueViewers: _int(s['unique_viewers']),
        totalOpens: _int(s['total_opens']),
        story1Viewers: _int(s['story_1_unique_viewers'] ?? s['unique_viewers']),
        story2Viewers: _int(s['story_2_unique_viewers']),
        story3Viewers: _int(s['story_3_unique_viewers']),
        reactions: parseReactionCounts(s['reactions']),
        reactionsTotal: _int(s['reactions_total']),
        commentsCount: _int(s['comments_count']),
      );

  static MyDailyVersesPage pageFromJson(Map<String, dynamic> json) {
    final meta = (json['meta'] as Map<String, dynamic>?) ?? const {};
    final totals = (meta['totals'] as Map<String, dynamic>?) ?? const {};
    final data = json['data'] is List ? json['data'] as List : const [];
    return MyDailyVersesPage(
      items: data.whereType<Map<String, dynamic>>().map(fromJson).toList(),
      totals: MyDailyVersesTotals(
        versesCount: _int(totals['verses_count']),
        publishedCount: _int(totals['published_count']),
        uniqueViewers: _int(totals['unique_viewers']),
        reactionsTotal: _int(totals['reactions_total']),
        commentsTotal: _int(totals['comments_total']),
      ),
      currentPage: (meta['current_page'] as num?)?.toInt() ?? 1,
      lastPage: (meta['last_page'] as num?)?.toInt() ?? 1,
    );
  }
}
