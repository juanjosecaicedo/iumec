import 'package:injectable/injectable.dart';
import '../entities/course_assessment.dart';
import '../repositories/course_assessment_repository.dart';

@lazySingleton
class GetAssessmentResultUseCase {
  final CourseAssessmentRepository _repository;
  const GetAssessmentResultUseCase(this._repository);

  Future<AssessmentResult> call(int attemptId) => _repository.getResult(attemptId);
}
