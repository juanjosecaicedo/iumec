import 'package:injectable/injectable.dart';
import '../entities/course_assessment.dart';
import '../repositories/course_assessment_repository.dart';

@lazySingleton
class StartAssessmentAttemptUseCase {
  final CourseAssessmentRepository _repository;
  const StartAssessmentAttemptUseCase(this._repository);

  Future<AssessmentAttempt> call(int assessmentId) => _repository.startAttempt(assessmentId);
}
