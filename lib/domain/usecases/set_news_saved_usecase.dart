import 'package:injectable/injectable.dart';
import '../entities/news_engagement.dart';
import '../repositories/news_engagement_repository.dart';

@lazySingleton
class SetNewsSavedUseCase {
  final NewsEngagementRepository _repository;
  const SetNewsSavedUseCase(this._repository);

  Future<NewsEngagement> call(int newsId, {required bool saved}) =>
      _repository.setSaved(newsId, saved: saved);
}
