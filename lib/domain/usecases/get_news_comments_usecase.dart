import 'package:injectable/injectable.dart';
import '../entities/news_comment.dart';
import '../repositories/news_engagement_repository.dart';

@lazySingleton
class GetNewsCommentsUseCase {
  final NewsEngagementRepository _repository;
  const GetNewsCommentsUseCase(this._repository);

  Future<NewsCommentPage> call(int newsId, {int page = 1}) =>
      _repository.getComments(newsId, page: page);
}
