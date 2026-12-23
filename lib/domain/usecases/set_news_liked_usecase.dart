import 'package:injectable/injectable.dart';
import '../entities/news_engagement.dart';
import '../repositories/news_engagement_repository.dart';

@lazySingleton
class SetNewsLikedUseCase {
  final NewsEngagementRepository _repository;
  const SetNewsLikedUseCase(this._repository);

  Future<NewsEngagement> call(int newsId, {required bool liked}) =>
      _repository.setLiked(newsId, liked: liked);
}
