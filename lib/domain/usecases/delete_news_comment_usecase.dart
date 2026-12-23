import 'package:injectable/injectable.dart';
import '../repositories/news_engagement_repository.dart';

@lazySingleton
class DeleteNewsCommentUseCase {
  final NewsEngagementRepository _repository;
  const DeleteNewsCommentUseCase(this._repository);

  Future<void> call(int newsId, int commentId) =>
      _repository.deleteComment(newsId, commentId);
}
