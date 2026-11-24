import 'package:injectable/injectable.dart';
import '../entities/daily_verse_engagement.dart';
import '../repositories/daily_verse_engagement_repository.dart';

@lazySingleton
class GetDailyVerseEngagementUseCase {
  final DailyVerseEngagementRepository _repository;

  const GetDailyVerseEngagementUseCase(this._repository);

  Future<DailyVerseEngagementSummary> call(int verseId, DailyVerseViewer viewer) =>
      _repository.getSummary(verseId, viewer);
}
