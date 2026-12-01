import 'package:injectable/injectable.dart';
import '../repositories/lesson_comment_repository.dart';

@lazySingleton
class DeleteLessonCommentUseCase {
  final LessonCommentRepository _repository;
  const DeleteLessonCommentUseCase(this._repository);

  Future<void> call(int commentId) => _repository.delete(commentId);
}
