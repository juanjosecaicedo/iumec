import 'package:injectable/injectable.dart';
import '../entities/course.dart';
import '../repositories/course_repository.dart';

@lazySingleton
class CompleteCourseLessonUseCase {
  final CourseRepository _repository;
  const CompleteCourseLessonUseCase(this._repository);

  Future<CourseEnrollment> call({
    required int lessonId,
    required int memberId,
  }) => _repository.completeLesson(lessonId: lessonId, memberId: memberId);
}
