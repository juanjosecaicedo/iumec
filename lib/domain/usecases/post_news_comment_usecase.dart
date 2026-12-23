import 'package:injectable/injectable.dart';
import '../entities/news_comment.dart';
import '../repositories/news_engagement_repository.dart';

@lazySingleton
class PostNewsCommentUseCase {
  final NewsEngagementRepository _repository;
  const PostNewsCommentUseCase(this._repository);

  Future<NewsComment> call(int newsId, {required String body, int? parentId}) =>
      _repository.postComment(newsId, body: body, parentId: parentId);
}
