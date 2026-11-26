import 'package:injectable/injectable.dart';
import '../repositories/course_repository.dart';

@lazySingleton
class RecordCourseLessonVideoViewUseCase {
  final CourseRepository _repo;
  const RecordCourseLessonVideoViewUseCase(this._repo);

  Future<int> call({
    required int lessonId,
    required int memberId,
  }) => _repo.recordLessonVideoView(lessonId: lessonId, memberId: memberId);
}
