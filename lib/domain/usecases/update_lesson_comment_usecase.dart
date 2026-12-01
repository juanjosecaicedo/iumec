import 'package:injectable/injectable.dart';
import '../entities/lesson_comment.dart';
import '../repositories/lesson_comment_repository.dart';

@lazySingleton
class UpdateLessonCommentUseCase {
  final LessonCommentRepository _repository;
  const UpdateLessonCommentUseCase(this._repository);

  Future<LessonComment> call(int commentId, String body) => _repository.update(commentId, body);
}
