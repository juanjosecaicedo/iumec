import '../../domain/entities/news_live_event.dart';

class NewsLiveEventModel extends NewsLiveEvent {
  const NewsLiveEventModel(
    super.change, {
    super.newsId,
    super.likesCount,
    super.commentsCount,
    super.sharesCount,
    super.likers,
  });

  /// Null for a change this version of the app does not know.
  static NewsLiveEventModel? tryParse(Object? data) {
    if (data is! Map) return null;
    final id = _int(data['id']);
    final change = switch (data['change']) {
      'engagement' => NewsLiveChange.engagement,
      'comments' => NewsLiveChange.comments,
      'entry' => NewsLiveChange.entry,
      'removed' => NewsLiveChange.removed,
      _ => null,
    };
    if (id == null || change == null) return null;
    final likers = data['liked_by'];
    return NewsLiveEventModel(
      change,
      newsId: id,
      likesCount: _int(data['likes_count']),
      commentsCount: _int(data['comments_count']),
      sharesCount: _int(data['shares_count']),
      likers: likers is List ? [for (final liker in likers.whereType<Map>()) _liker(liker)] : null,
    );
  }

  /// Ids come as "member-12" or "user-3".
  static NewsLiker _liker(Map<dynamic, dynamic> json) {
    final id = '${json['id']}'.split('-');
    return NewsLiker(
      memberId: id.first == 'member' ? _int(id.last) : null,
      name: '${json['name'] ?? ''}',
    );
  }

  static int? _int(Object? value) => value is int ? value : int.tryParse('${value ?? ''}');
}
