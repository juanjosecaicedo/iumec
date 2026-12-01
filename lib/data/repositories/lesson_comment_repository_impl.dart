import 'package:injectable/injectable.dart';
import '../../domain/entities/lesson_comment.dart';
import '../../domain/repositories/lesson_comment_repository.dart';
import '../sources/remote/lesson_comment_remote_data_source.dart';

@LazySingleton(as: LessonCommentRepository)
class LessonCommentRepositoryImpl implements LessonCommentRepository {
  final LessonCommentRemoteDataSource _remote;
  const LessonCommentRepositoryImpl(this._remote);

  @override
  Future<LessonCommentPage> getComments(int lessonId, {int page = 1, String? type}) =>
      _remote.getComments(lessonId, page: page, type: type);

  @override
  Future<LessonComment> post(int lessonId, {required String body, String? type, int? parentId}) =>
      _remote.post(lessonId, body: body, type: type, parentId: parentId);

  @override
  Future<LessonComment> update(int commentId, String body) => _remote.update(commentId, body);

  @override
  Future<void> delete(int commentId) => _remote.delete(commentId);

  @override
  Future<LessonComment> resolve(int commentId, {required bool resolved, int? acceptedReplyId}) =>
      _remote.resolve(commentId, resolved: resolved, acceptedReplyId: acceptedReplyId);
}
