import 'package:injectable/injectable.dart';
import '../entities/news_comment.dart';
import '../repositories/news_engagement_repository.dart';

@lazySingleton
class SetNewsCommentLikedUseCase {
  final NewsEngagementRepository _repository;
  const SetNewsCommentLikedUseCase(this._repository);

  Future<NewsComment> call(int newsId, int commentId, {required bool liked}) =>
      _repository.setCommentLiked(newsId, commentId, liked: liked);
}
