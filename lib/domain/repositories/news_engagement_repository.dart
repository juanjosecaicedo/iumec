import '../entities/news_comment.dart';
import '../entities/news_engagement.dart';

abstract class NewsEngagementRepository {
  Future<NewsEngagement> setLiked(int newsId, {required bool liked});
  Future<NewsEngagement> setSaved(int newsId, {required bool saved});
  Future<NewsEngagement> share(int newsId);
  Future<NewsCommentPage> getComments(int newsId, {int page = 1});
  Future<NewsComment> postComment(int newsId, {required String body, int? parentId});
  Future<void> deleteComment(int newsId, int commentId);
  Future<NewsComment> setCommentLiked(int newsId, int commentId, {required bool liked});
}
