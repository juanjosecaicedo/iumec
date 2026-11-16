import 'package:injectable/injectable.dart';
import '../entities/course.dart';
import '../repositories/course_repository.dart';

@lazySingleton
class GetMyCourseEnrollmentsUseCase {
  final CourseRepository _repository;
  const GetMyCourseEnrollmentsUseCase(this._repository);

  Future<CourseEnrollmentPage> call({
    required int memberId,
    int page = 1,
    int perPage = 15,
  }) => _repository.getMyEnrollments(
        memberId: memberId,
        page: page,
        perPage: perPage,
      );
}
