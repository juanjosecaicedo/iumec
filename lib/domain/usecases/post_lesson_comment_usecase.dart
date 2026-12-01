import 'package:injectable/injectable.dart';
import '../entities/lesson_comment.dart';
import '../repositories/lesson_comment_repository.dart';

@lazySingleton
class PostLessonCommentUseCase {
  final LessonCommentRepository _repository;
  const PostLessonCommentUseCase(this._repository);

  Future<LessonComment> call(int lessonId, {required String body, String? type, int? parentId}) =>
      _repository.post(lessonId, body: body, type: type, parentId: parentId);
}
