import 'package:injectable/injectable.dart';
import '../entities/lesson_comment.dart';
import '../repositories/lesson_comment_repository.dart';

@lazySingleton
class GetLessonCommentsUseCase {
  final LessonCommentRepository _repository;
  const GetLessonCommentsUseCase(this._repository);

  Future<LessonCommentPage> call(int lessonId, {int page = 1, String? type}) =>
      _repository.getComments(lessonId, page: page, type: type);
}
