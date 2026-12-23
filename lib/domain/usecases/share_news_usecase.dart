import 'package:injectable/injectable.dart';
import '../entities/news_engagement.dart';
import '../repositories/news_engagement_repository.dart';

@lazySingleton
class ShareNewsUseCase {
  final NewsEngagementRepository _repository;
  const ShareNewsUseCase(this._repository);

  Future<NewsEngagement> call(int newsId) =>
      _repository.share(newsId);
}
