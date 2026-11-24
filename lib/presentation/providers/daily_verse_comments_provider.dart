import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/daily_verse_engagement.dart';
import '../../domain/usecases/add_daily_verse_comment_usecase.dart';
import '../../domain/usecases/delete_daily_verse_comment_usecase.dart';
import '../../domain/usecases/get_daily_verse_comments_usecase.dart';
import 'safe_notifier_mixin.dart';

/// Paginated comments of a daily verse plus composer/delete actions.
@injectable
class DailyVerseCommentsProvider extends ChangeNotifier with SafeNotifierMixin {
  final GetDailyVerseCommentsUseCase _getComments;
  final AddDailyVerseCommentUseCase _addComment;
  final DeleteDailyVerseCommentUseCase _deleteComment;

  DailyVerseCommentsProvider(this._getComments, this._addComment, this._deleteComment);

  late int _verseId;
  late DailyVerseViewer _viewer;
  final List<DailyVerseComment> _items = [];
  int _page = 1;
  bool _hasMore = false;
  bool _loading = false;
  bool _sending = false;
  String? _error;

  List<DailyVerseComment> get items => List.unmodifiable(_items);
  bool get hasMore => _hasMore;
  bool get loading => _loading;
  bool get sending => _sending;
  String? get error => _error;

  Future<void> load(int verseId, DailyVerseViewer viewer) {
    _verseId = verseId;
    _viewer = viewer;
    _items.clear();
    _page = 0;
    return loadMore();
  }

  Future<void> loadMore() async {
    if (_loading) return;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final page = await _getComments(_verseId, _viewer, page: _page + 1);
      _items.addAll(page.items);
      _page = page.currentPage;
      _hasMore = page.hasMore;
    } on Failure catch (f) {
      _error = f.message;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Returns an error message to show, or null when the comment was posted.
  Future<String?> send(String body, {String? authorName}) async {
    if (_sending || body.trim().isEmpty) return null;
    _sending = true;
    notifyListeners();
    try {
      final comment = await _addComment(_verseId, _viewer, body: body.trim(), authorName: authorName);
      _items.insert(0, comment);
      return null;
    } on Failure catch (f) {
      return f.message;
    } finally {
      _sending = false;
      notifyListeners();
    }
  }

  Future<String?> delete(DailyVerseComment comment) async {
    final index = _items.indexOf(comment);
    if (index < 0) return null;
    _items.removeAt(index);
    notifyListeners();
    try {
      await _deleteComment(_verseId, comment.id, _viewer);
      return null;
    } on Failure catch (f) {
      _items.insert(index, comment);
      notifyListeners();
      return f.message;
    }
  }
}
