import 'package:injectable/injectable.dart';
import '../entities/course.dart';
import '../repositories/course_repository.dart';

@lazySingleton
class GetCourseCertificateUseCase {
  final CourseRepository _repository;
  const GetCourseCertificateUseCase(this._repository);

  Future<CourseCertificateDetail> call({
    required int enrollmentId,
    required int memberId,
  }) => _repository.getCertificate(
        enrollmentId: enrollmentId,
        memberId: memberId,
      );
}
