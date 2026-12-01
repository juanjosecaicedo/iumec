import 'package:injectable/injectable.dart';
import '../../domain/entities/course_assessment.dart';
import '../../domain/repositories/course_assessment_repository.dart';
import '../sources/remote/course_assessment_remote_data_source.dart';

@LazySingleton(as: CourseAssessmentRepository)
class CourseAssessmentRepositoryImpl implements CourseAssessmentRepository {
  final CourseAssessmentRemoteDataSource _remote;
  const CourseAssessmentRepositoryImpl(this._remote);

  @override
  Future<AssessmentSummary> getSummary(int assessmentId) => _remote.getSummary(assessmentId);

  @override
  Future<AssessmentAttempt> startAttempt(int assessmentId) => _remote.startAttempt(assessmentId);

  @override
  Future<AssessmentResult> submit(int attemptId, Map<int, int?> answers) => _remote.submit(attemptId, answers);

  @override
  Future<AssessmentResult> getResult(int attemptId) => _remote.getResult(attemptId);
}
