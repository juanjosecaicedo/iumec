import '../entities/daily_verse.dart';
import '../entities/daily_verse_engagement.dart';
import '../entities/daily_verse_my_assignment.dart';
import '../entities/daily_verse_video.dart';

abstract class DailyVerseRepository {
  /// Today's verse for this viewer. Reuses the copy stored on the device
  /// while it is fresh (see `DailyVerseFreshness`) unless [forceRefresh].
  Future<DailyVerseToday> getToday({
    int? churchId,
    int? memberId,
    String? documentNumber,
    bool forceRefresh = false,
  });

  /// Stores the counters the viewer just saw in the story into the cached
  /// copy, so the home shows them without asking the server again.
  Future<void> cacheEngagement({
    int? churchId,
    int? memberId,
    String? documentNumber,
    required DailyVerseEngagementSummary engagement,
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

