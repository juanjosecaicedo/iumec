import 'package:injectable/injectable.dart';
import '../entities/course.dart';
import '../repositories/course_repository.dart';

@lazySingleton
class GetCoursesUseCase {
  final CourseRepository _repository;
  const GetCoursesUseCase(this._repository);

  Future<CoursePage> call({
    required int memberId,
    String? level,
    String? search,
    int page = 1,
    int perPage = 15,
  }) => _repository.getCourses(
        memberId: memberId,
        level: level,
        search: search,
        page: page,
        perPage: perPage,
      );
}
