import 'package:injectable/injectable.dart';
import '../../domain/entities/news_comment.dart';
import '../../domain/entities/news_engagement.dart';
import '../../domain/repositories/news_engagement_repository.dart';
import '../sources/remote/news_engagement_remote_data_source.dart';

@LazySingleton(as: NewsEngagementRepository)
class NewsEngagementRepositoryImpl implements NewsEngagementRepository {
  final NewsEngagementRemoteDataSource _remote;
  const NewsEngagementRepositoryImpl(this._remote);

  @override
  Future<NewsEngagement> setLiked(int newsId, {required bool liked}) => _remote.setLiked(newsId, liked);

  @override
  Future<NewsEngagement> setSaved(int newsId, {required bool saved}) => _remote.setSaved(newsId, saved);

  @override
  Future<NewsEngagement> share(int newsId) => _remote.share(newsId);

  @override
  Future<NewsCommentPage> getComments(int newsId, {int page = 1}) => _remote.getComments(newsId, page: page);

  @override
  Future<NewsComment> postComment(int newsId, {required String body, int? parentId}) =>
      _remote.postComment(newsId, body: body, parentId: parentId);

  @override
  Future<void> deleteComment(int newsId, int commentId) => _remote.deleteComment(newsId, commentId);

  @override
  Future<NewsComment> setCommentLiked(int newsId, int commentId, {required bool liked}) =>
      _remote.setCommentLiked(newsId, commentId, liked);
}
