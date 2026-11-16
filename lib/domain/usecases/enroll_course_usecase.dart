import 'package:injectable/injectable.dart';
import '../entities/course.dart';
import '../repositories/course_repository.dart';

@lazySingleton
class EnrollCourseUseCase {
  final CourseRepository _repository;
  const EnrollCourseUseCase(this._repository);

  Future<CourseEnrollment> call({
    required int courseId,
    required int memberId,
  }) => _repository.enrollInCourse(courseId: courseId, memberId: memberId);
}
