import '../entities/daily_verse.dart';

abstract class DailyVerseRepository {
  Future<DailyVerseToday> getToday({
    int? churchId,
    int? memberId,
    String? documentNumber,
  });

  Future<void> recordView(RecordDailyVerseViewParams params);
}

