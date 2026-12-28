import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/news_comment.dart';
import '../../domain/usecases/delete_news_comment_usecase.dart';
import '../../domain/usecases/get_news_comments_usecase.dart';
import '../../domain/usecases/post_news_comment_usecase.dart';
import '../../domain/usecases/set_news_comment_liked_usecase.dart';
import 'safe_notifier_mixin.dart';

/// Comments of one news entry and who is being answered.
@injectable
class NewsCommentsProvider extends ChangeNotifier with SafeNotifierMixin {
  final GetNewsCommentsUseCase _get;
  final PostNewsCommentUseCase _post;
  final DeleteNewsCommentUseCase _delete;
  final SetNewsCommentLikedUseCase _setLiked;

  NewsCommentsProvider(this._get, this._post, this._delete, this._setLiked);

  int _newsId = 0;
  List<NewsComment> _items = [];
  int _page = 0;
  int _lastPage = 1;
  bool _loading = false;
  bool _sending = false;
  bool _enabled = true;
  bool _stale = false;
  String? _error;
  NewsComment? _replyTo;
  final Set<int> _openThreads = {};

  List<NewsComment> get items => _items;
  bool get loading => _loading;
  bool get sending => _sending;
  bool get enabled => _enabled;
  bool get loaded => _page > 0;
  bool get hasMore => _page < _lastPage;
  String? get error => _error;
  NewsComment? get replyTo => _replyTo;

  /// Whether the replies of [comment] are shown; they start folded.
  bool isOpen(NewsComment comment) => _openThreads.contains(comment.id);

  void toggleReplies(NewsComment comment) {
    if (!_openThreads.remove(comment.id)) _openThreads.add(comment.id);
    notifyListeners();
  }

  Future<void> open(int newsId) {
    _newsId = newsId;
    return refresh();
  }

  Future<void> refresh() => _load(1);

  Future<void> loadMore() async {
    if (hasMore) await _load(_page + 1);
  }

  Future<void> _load(int page) async {
    if (_loading) return;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final result = await _get(_newsId, page: page);
      _items = page == 1 ? result.items : [..._items, ...result.items];
      _page = result.currentPage;
      _lastPage = result.lastPage;
      _enabled = result.commentsEnabled;
    } on Failure catch (f) {
      _error = f.message;
    }
    _finishLoading();
  }

  /// Reads again every page already on screen, without a spinner: someone else
  /// commented. Asked while loading, it runs right after.
  Future<void> refreshLive() async {
    if (_loading) {
      _stale = true;
      return;
    }
    _loading = true;
    _stale = false;
    try {
      final items = <NewsComment>[];
      final wanted = _page < 1 ? 1 : _page;
      for (var page = 1; page <= wanted; page++) {
        final result = await _get(_newsId, page: page);
        items.addAll(result.items);
        _page = result.currentPage;
        _lastPage = result.lastPage;
        _enabled = result.commentsEnabled;
        if (page >= result.lastPage) break;
      }
      _items = items;
      _error = null;
    } on Failure catch (_) {
      // What is on screen still holds.
    }
    _finishLoading();
  }

  void _finishLoading() {
    _loading = false;
    notifyListeners();
    if (_stale) refreshLive();
  }

  void setReplyTo(NewsComment? comment) {
    _replyTo = comment;
    notifyListeners();
  }

  /// Returns an error message, or null when posted.
  Future<String?> send(String body) => _run(() async {
    final answered = _replyTo;
    await _post(_newsId, body: body.trim(), parentId: answered?.id);
    // One's own reply must be in sight.
    if (answered != null) _openThreads.add(answered.parentId ?? answered.id);
    _replyTo = null;
  });

  Future<String?> remove(NewsComment comment) => _run(() => _delete(_newsId, comment.id));

  Future<String?> toggleLike(NewsComment comment) =>
      _run(() => _setLiked(_newsId, comment.id, liked: !comment.isLiked));

  /// Runs a change and reads the comments again, so order and totals stay right.
  Future<String?> _run(Future<void> Function() action) async {
    if (_sending) return null;
    _sending = true;
    notifyListeners();
    String? message;
    try {
      await action();
    } on Failure catch (f) {
      message = f.message;
    }
    _sending = false;
    notifyListeners();
    if (message == null) await refreshLive();
    return message;
  }
}
