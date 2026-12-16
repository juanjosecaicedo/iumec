import '../entities/daily_verse.dart';
import '../entities/daily_verse_my_assignment.dart';
import '../entities/daily_verse_video.dart';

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

  /// Uploads the video and reports progress from 0 to 1.
  Future<DailyVerseUploadedVideo> uploadVideo({
    required String token,
    required DailyVerseVideoFile file,
    required void Function(double progress) onProgress,
  });

  Future<DailyVerse> submitVerse({
    required String token,
    required Map<String, dynamic> data,
  });
}

