import 'package:injectable/injectable.dart';
import '../entities/course_assessment.dart';
import '../repositories/course_assessment_repository.dart';

@lazySingleton
class SubmitAssessmentAttemptUseCase {
  final CourseAssessmentRepository _repository;
  const SubmitAssessmentAttemptUseCase(this._repository);

  Future<AssessmentResult> call(int attemptId, Map<int, int?> answers) => _repository.submit(attemptId, answers);
}
