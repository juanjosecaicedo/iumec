import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/news.dart';
import '../../domain/entities/news_engagement.dart';
import '../../domain/entities/news_live_event.dart';
import '../../domain/usecases/set_news_liked_usecase.dart';
import '../../domain/usecases/set_news_saved_usecase.dart';
import '../../domain/usecases/share_news_usecase.dart';

/// Latest reactions of each news entry, shared by the feed and the detail so
/// both always show the same. Changes show before the server answers.
@lazySingleton
class NewsEngagementProvider extends ChangeNotifier {
  final SetNewsLikedUseCase _setLiked;
  final SetNewsSavedUseCase _setSaved;
  final ShareNewsUseCase _share;

  NewsEngagementProvider(this._setLiked, this._setSaved, this._share);

  final Map<int, NewsEngagement> _latest = {};
  final Set<(int, String)> _busy = {};

  NewsEngagement of(News news) => _latest[news.id] ?? news.engagement;

  /// Takes the totals of an entry just loaded from the server.
  void sync(News news) => _put(news.id, news.engagement);

  /// Takes the totals of entries just read again. One being changed right now
  /// waits for its own answer.
  void syncAll(Iterable<News> items) {
    for (final news in items) {
      if (!_busy.any((change) => change.$1 == news.id)) _latest[news.id] = news.engagement;
    }
    notifyListeners();
  }

  /// Someone else reacted to [news].
  void applyLive(News news, NewsLiveEvent event, {int? memberId}) =>
      _put(news.id, of(news).withLive(event, memberId: memberId));

  /// Forgets everything, when a fresh feed is loaded.
  void reset() {
    if (_latest.isEmpty) return;
    _latest.clear();
    notifyListeners();
  }

  /// Returns an error message, or null when done.
  Future<String?> toggleLike(News news) {
    final before = of(news);
    final liked = !before.isLiked;
    return _change(news, 'like', before.withLiked(liked), () => _setLiked(news.id, liked: liked));
  }

  Future<String?> toggleSave(News news) {
    final before = of(news);
    final saved = !before.isSaved;
    return _change(news, 'save', before.withSaved(saved), () => _setSaved(news.id, saved: saved));
  }

  /// Counting a share is not worth an error message.
  Future<void> countShare(News news) => _change(news, 'share', of(news), () => _share(news.id));

  Future<String?> _change(
    News news,
    String action,
    NewsEngagement expected,
    Future<NewsEngagement> Function() send,
  ) async {
    if (!_busy.add((news.id, action))) return null;
    final before = of(news);
    _put(news.id, expected);
    try {
      _put(news.id, await send());
      return null;
    } on Failure catch (f) {
      _put(news.id, before);
      return f.message;
    } finally {
      _busy.remove((news.id, action));
    }
  }

  void _put(int id, NewsEngagement value) {
    _latest[id] = value;
    notifyListeners();
  }
}
