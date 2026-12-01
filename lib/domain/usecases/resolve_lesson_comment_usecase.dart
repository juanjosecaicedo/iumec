import 'package:injectable/injectable.dart';
import '../entities/lesson_comment.dart';
import '../repositories/lesson_comment_repository.dart';

@lazySingleton
class ResolveLessonCommentUseCase {
  final LessonCommentRepository _repository;
  const ResolveLessonCommentUseCase(this._repository);

  Future<LessonComment> call(int commentId, {required bool resolved, int? acceptedReplyId}) =>
      _repository.resolve(commentId, resolved: resolved, acceptedReplyId: acceptedReplyId);
}
