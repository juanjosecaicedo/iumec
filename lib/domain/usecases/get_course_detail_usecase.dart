import 'package:injectable/injectable.dart';
import '../entities/course.dart';
import '../repositories/course_repository.dart';

@lazySingleton
class GetCourseDetailUseCase {
  final CourseRepository _repository;
  const GetCourseDetailUseCase(this._repository);

  Future<Course> call({required int courseId, required int memberId}) =>
      _repository.getCourseDetail(courseId: courseId, memberId: memberId);
}
