import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/daily_verse.dart';
import '../../domain/entities/daily_verse_engagement.dart';
import '../../domain/entities/daily_verse_freshness.dart';
import '../../domain/entities/daily_verse_my_assignment.dart';
import '../../domain/repositories/daily_verse_repository.dart';
import '../../domain/entities/daily_verse_video.dart';
import '../models/daily_verse_engagement_model.dart';
import '../models/daily_verse_model.dart';
import '../sources/local/daily_verse_today_cache.dart';
import '../sources/remote/daily_verse_content_remote_data_source.dart';
import '../sources/remote/daily_verse_remote_data_source.dart';
import '../sources/remote/daily_verse_video_uploader.dart';

@LazySingleton(as: DailyVerseRepository)
class DailyVerseRepositoryImpl implements DailyVerseRepository {
  final DailyVerseRemoteDataSource _remote;
  final DailyVerseContentRemoteDataSource _content;
  final DailyVerseVideoUploader _uploader;
  final DailyVerseTodayCache _cache;

  const DailyVerseRepositoryImpl(
    this._remote,
    this._content,
    this._uploader,
    this._cache,
  );

  static String _context(int? churchId, int? memberId, String? documentNumber) =>
      '$churchId|$memberId|${documentNumber?.trim() ?? ''}';

  @override
  Future<DailyVerseToday> getToday({
    int? churchId,
    int? memberId,
    String? documentNumber,
    bool forceRefresh = false,
  }) async {
    final context = _context(churchId, memberId, documentNumber);
    final cached = await _cache.read(context);
    if (!forceRefresh && cached != null && cached.isFreshAt(DateTime.now())) {
      return cached;
    }

    try {
      final body = await _remote.getTodayJson(
        churchId: churchId,
        memberId: memberId,
        documentNumber: documentNumber,
      );
      final fetchedAt = DateTime.now();
      await _cache.save(context, body, fetchedAt);
      return DailyVerseTodayModel.fromJson(body, fetchedAt: fetchedAt);
    } on NetworkFailure {
      // Offline: today's stored copy beats an error screen.
      if (cached != null && cached.isFromSameDayAs(DateTime.now())) {
        return cached;
      }
      rethrow;
    }
  }

  @override
  Future<void> cacheEngagement({
    int? churchId,
    int? memberId,
    String? documentNumber,
    required DailyVerseEngagementSummary engagement,
  }) {
    return _cache.updateEngagement(
      _context(churchId, memberId, documentNumber),
      DailyVerseEngagementSummaryModel.toJson(engagement),
    );
  }

  @override
  Future<void> recordView(RecordDailyVerseViewParams params) {
    return _remote.recordView(params);
  }

  @override
  Future<DailyVerseMyAssignmentResponse> getMyAssignment({
    int? churchId,
    int? memberId,
    String? documentNumber,
  }) {
    return _remote.getMyAssignment(
      churchId: churchId,
      memberId: memberId,
      documentNumber: documentNumber,
    );
  }

  @override
  Future<void> respondAssignment({
    required String token,
    required String decision,
    String? reason,
  }) {
    return _content.respond(token: token, decision: decision, reason: reason);
  }

  @override
  Future<DailyVerseUploadedVideo> uploadVideo({
    required String token,
    required DailyVerseVideoFile file,
    required void Function(double progress) onProgress,
  }) {
    return _uploader.upload(token: token, file: file, onProgress: onProgress);
  }

  @override
  Future<DailyVerse> submitVerse({
    required String token,
    required Map<String, dynamic> data,
  }) {
    return _content.submit(token: token, data: data);
  }
}
