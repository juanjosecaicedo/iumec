import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import '../../models/lesson_comment_model.dart';
import 'member_api_client.dart';

/// Questions, comments and suggestions under a lesson, with one level of replies.
@lazySingleton
class LessonCommentRemoteDataSource {
  final MemberApiClient _api;
  LessonCommentRemoteDataSource(http.Client client) : _api = MemberApiClient(client);

  Future<LessonCommentPageModel> getComments(int lessonId, {int page = 1, String? type}) async {
    final query = {'page': '$page', 'per_page': '20', if (type != null) 'type': type};
    return LessonCommentPageModel.fromJson(await _api.get('/course-lessons/$lessonId/comments', query: query));
  }

  Future<LessonCommentModel> post(int lessonId, {required String body, String? type, int? parentId}) async {
    final response = await _api.post('/course-lessons/$lessonId/comments', {
      'body': body,
      if (type != null) 'type': type,
      if (parentId != null) 'parent_id': parentId,
    });
    return LessonCommentModel.fromJson(MemberApiClient.data(response));
  }

  Future<LessonCommentModel> update(int commentId, String body) async =>
      LessonCommentModel.fromJson(MemberApiClient.data(await _api.patch('/course-lesson-comments/$commentId', {'body': body})));

  Future<void> delete(int commentId) => _api.delete('/course-lesson-comments/$commentId');

  Future<LessonCommentModel> resolve(int commentId, {required bool resolved, int? acceptedReplyId}) async {
    final response = await _api.patch('/course-lesson-comments/$commentId/resolve', {
      'resolved': resolved,
      if (acceptedReplyId != null) 'accepted_reply_id': acceptedReplyId,
    });
    return LessonCommentModel.fromJson(MemberApiClient.data(response));
  }
}
