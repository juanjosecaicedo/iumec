import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/lesson_comment.dart';
import '../../domain/usecases/delete_lesson_comment_usecase.dart';
import '../../domain/usecases/get_lesson_comments_usecase.dart';
import '../../domain/usecases/post_lesson_comment_usecase.dart';
import '../../domain/usecases/resolve_lesson_comment_usecase.dart';
import '../../domain/usecases/update_lesson_comment_usecase.dart';
import 'safe_notifier_mixin.dart';

/// Discussion of one lesson: threads, filters, the composer and its reply target.
@injectable
class LessonDiscussionProvider extends ChangeNotifier with SafeNotifierMixin {
  final GetLessonCommentsUseCase _get;
  final PostLessonCommentUseCase _post;
  final UpdateLessonCommentUseCase _update;
  final DeleteLessonCommentUseCase _delete;
  final ResolveLessonCommentUseCase _resolve;

  LessonDiscussionProvider(this._get, this._post, this._update, this._delete, this._resolve);

  int _lessonId = 0;
  List<LessonComment> _items = [];
  int _page = 0;
  int _lastPage = 1;
  int _questionsOpen = 0;
  bool _loading = false;
  String? _error;
  String? _filter;
  String _composerType = LessonCommentType.question;
  LessonComment? _replyTo;
  bool _posting = false;

  List<LessonComment> get items => _items;
  bool get loading => _loading;
  String? get error => _error;
  bool get hasMore => _page < _lastPage;
  int get questionsOpen => _questionsOpen;
  String? get filter => _filter;
  String get composerType => _composerType;
  LessonComment? get replyTo => _replyTo;
  bool get posting => _posting;

  Future<void> open(int lessonId) {
    _lessonId = lessonId;
    return refresh();
  }

  Future<void> refresh() async {
    _page = 0;
    _lastPage = 1;
    await loadMore(reset: true);
  }

  Future<void> loadMore({bool reset = false}) async {
    if (_loading || (!reset && !hasMore)) return;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final page = await _get(_lessonId, page: _page + 1, type: _filter);
      _items = reset ? page.items : [..._items, ...page.items];
      _page = page.currentPage;
      _lastPage = page.lastPage;
      _questionsOpen = page.questionsOpen;
    } on Failure catch (f) {
      _error = f.message;
    }
    _loading = false;
    notifyListeners();
  }

  void setFilter(String? type) {
    if (_filter == type) return;
    _filter = type;
    refresh();
  }

  void setComposerType(String type) {
    _composerType = type;
    notifyListeners();
  }

  void setReplyTo(LessonComment? comment) {
    _replyTo = comment == null || comment.isRoot ? comment : _items.where((c) => c.id == comment.parentId).firstOrNull ?? comment;
    notifyListeners();
  }

  /// Returns an error message, or null when posted.
  Future<String?> send(String body) => _run(() async {
        final parent = _replyTo;
        await _post(_lessonId, body: body.trim(), type: parent == null ? _composerType : null, parentId: parent?.id);
        _replyTo = null;
      });

  Future<String?> edit(LessonComment comment, String body) => _run(() => _update(comment.id, body.trim()));

  Future<String?> remove(LessonComment comment) => _run(() => _delete(comment.id));

  Future<String?> resolve(LessonComment question, {required bool resolved, int? acceptedReplyId}) =>
      _run(() => _resolve(question.id, resolved: resolved, acceptedReplyId: acceptedReplyId));

  /// Runs a change and reloads the threads so counts and order stay right.
  Future<String?> _run(Future<void> Function() action) async {
    _posting = true;
    notifyListeners();
    String? message;
    try {
      await action();
    } on Failure catch (f) {
      message = f.message;
    }
    _posting = false;
    notifyListeners();
    if (message == null) await refresh();
    return message;
  }
}
