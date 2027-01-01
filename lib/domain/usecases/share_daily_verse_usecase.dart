import 'package:injectable/injectable.dart';
import '../entities/daily_verse_engagement.dart';
import '../repositories/daily_verse_engagement_repository.dart';

@lazySingleton
class ShareDailyVerseUseCase {
  final DailyVerseEngagementRepository _repository;

  const ShareDailyVerseUseCase(this._repository);

  Future<DailyVerseEngagementSummary> call(int verseId, DailyVerseViewer viewer) =>
      _repository.share(verseId, viewer);
}
