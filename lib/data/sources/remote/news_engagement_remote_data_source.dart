import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import '../../models/news_comment_model.dart';
import '../../models/news_engagement_model.dart';
import 'member_api_client.dart';

/// Likes, saves, shares and comments of the news.
@lazySingleton
class NewsEngagementRemoteDataSource {
  final MemberApiClient _api;
  NewsEngagementRemoteDataSource(http.Client client) : _api = MemberApiClient(client);

  Future<NewsEngagementModel> setLiked(int newsId, bool liked) => _toggle('/news/$newsId/like', liked);

  Future<NewsEngagementModel> setSaved(int newsId, bool saved) => _toggle('/news/$newsId/save', saved);

  Future<NewsEngagementModel> share(int newsId) async =>
      NewsEngagementModel.fromJson(MemberApiClient.data(await _api.post('/news/$newsId/share')));

  Future<NewsCommentPageModel> getComments(int newsId, {int page = 1}) async => NewsCommentPageModel.fromJson(
    await _api.get('/news/$newsId/comments', query: {'page': '$page', 'per_page': '20'}),
  );

  Future<NewsCommentModel> postComment(int newsId, {required String body, int? parentId}) async {
    final response = await _api.post('/news/$newsId/comments', {
      'body': body,
      if (parentId != null) 'parent_id': parentId,
    });
    return NewsCommentModel.fromJson(MemberApiClient.data(response));
  }

  Future<void> deleteComment(int newsId, int commentId) => _api.delete('/news/$newsId/comments/$commentId');

  Future<NewsCommentModel> setCommentLiked(int newsId, int commentId, bool liked) async =>
      NewsCommentModel.fromJson(MemberApiClient.data(await _put('/news/$newsId/comments/$commentId/like', liked)));

  Future<NewsEngagementModel> _toggle(String path, bool on) async =>
      NewsEngagementModel.fromJson(MemberApiClient.data(await _put(path, on)));

  Future<Map<String, dynamic>> _put(String path, bool on) => on ? _api.put(path, const {}) : _api.delete(path);
}
