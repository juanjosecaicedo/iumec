import '../entities/lesson_comment.dart';

abstract class LessonCommentRepository {
  Future<LessonCommentPage> getComments(int lessonId, {int page = 1, String? type});

  Future<LessonComment> post(int lessonId, {required String body, String? type, int? parentId});

  Future<LessonComment> update(int commentId, String body);

  Future<void> delete(int commentId);

  Future<LessonComment> resolve(int commentId, {required bool resolved, int? acceptedReplyId});
}
