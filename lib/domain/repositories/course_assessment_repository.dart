import '../entities/course_assessment.dart';

abstract class CourseAssessmentRepository {
  Future<AssessmentSummary> getSummary(int assessmentId);

  /// Opens a new attempt, or returns the one still running.
  Future<AssessmentAttempt> startAttempt(int assessmentId);

  Future<AssessmentResult> submit(int attemptId, Map<int, int?> answers);

  Future<AssessmentResult> getResult(int attemptId);
}
