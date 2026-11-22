import '../entities/daily_verse.dart';
import '../entities/daily_verse_my_assignment.dart';

abstract class DailyVerseRepository {
  Future<DailyVerseToday> getToday({
    int? churchId,
    int? memberId,
    String? documentNumber,
  });

  Future<void> recordView(RecordDailyVerseViewParams params);

  Future<DailyVerseMyAssignmentResponse> getMyAssignment({
    int? churchId,
    int? memberId,
    String? documentNumber,
  });

  Future<void> respondAssignment({
    required String token,
    required String decision,
    String? reason,
  });

  Future<Map<String, dynamic>> uploadVideoFile({
    required String token,
    required String filePath,
  });

  Future<DailyVerse> submitVerse({
    required String token,
    required Map<String, dynamic> data,
  });
}

