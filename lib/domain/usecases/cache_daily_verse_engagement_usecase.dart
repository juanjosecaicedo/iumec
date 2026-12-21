import 'package:injectable/injectable.dart';
import '../entities/daily_verse_engagement.dart';
import '../repositories/daily_verse_repository.dart';
import 'get_today_daily_verse_usecase.dart';

/// Saves the counters seen in the story into the stored daily verse, so the
/// home is up to date without another request.
@lazySingleton
class CacheDailyVerseEngagementUseCase {
  final DailyVerseRepository _repository;

  const CacheDailyVerseEngagementUseCase(this._repository);

  Future<void> call(
    GetTodayDailyVerseParams context,
    DailyVerseEngagementSummary engagement,
  ) {
    return _repository.cacheEngagement(
      churchId: context.churchId,
      memberId: context.memberId,
      documentNumber: context.documentNumber,
      engagement: engagement,
    );
  }
}
