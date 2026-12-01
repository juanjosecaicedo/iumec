import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import '../../models/course_assessment_model.dart';
import 'member_api_client.dart';

/// Course evaluations: start or resume an attempt, send it, read its result.
@lazySingleton
class CourseAssessmentRemoteDataSource {
  final MemberApiClient _api;
  CourseAssessmentRemoteDataSource(http.Client client) : _api = MemberApiClient(client);

  Future<AssessmentSummaryModel> getSummary(int assessmentId) async =>
      AssessmentSummaryModel.fromJson(MemberApiClient.data(await _api.get('/course-assessments/$assessmentId')));

  Future<AssessmentAttemptModel> startAttempt(int assessmentId) async =>
      AssessmentAttemptModel.fromJson(MemberApiClient.data(await _api.post('/course-assessments/$assessmentId/attempts')));

  Future<AssessmentResultModel> getResult(int attemptId) async =>
      AssessmentResultModel.fromJson(MemberApiClient.data(await _api.get('/course-assessment-attempts/$attemptId')));

  /// [answers] maps question id to the chosen option id (null = left blank).
  Future<AssessmentResultModel> submit(int attemptId, Map<int, int?> answers) async {
    final body = await _api.post('/course-assessment-attempts/$attemptId/submit', {
      'answers': [
        for (final entry in answers.entries) {'question_id': entry.key, 'option_id': entry.value},
      ],
    });
    return AssessmentResultModel.fromJson(MemberApiClient.data(body));
  }
}
