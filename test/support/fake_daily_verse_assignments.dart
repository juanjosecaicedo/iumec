import 'package:iumec/core/errors/failures.dart';
import 'package:iumec/domain/entities/daily_verse_engagement.dart';
import 'package:iumec/domain/entities/daily_verse.dart';
import 'package:iumec/domain/entities/daily_verse_draft.dart';
import 'package:iumec/domain/entities/daily_verse_my_assignment.dart';
import 'package:iumec/domain/entities/daily_verse_video.dart';
import 'package:iumec/domain/repositories/daily_verse_repository.dart';

/// A daily verse repository for the assignment card and the form's tests.
class FakeAssignmentsRepository implements DailyVerseRepository {
  DailyVerseMyAssignmentResponse response = const DailyVerseMyAssignmentResponse(hasAssignment: false);
  final List<String> decisions = [];
  Map<String, dynamic>? sent;
  Failure? submitError;

  @override
  Future<DailyVerseMyAssignmentResponse> getMyAssignment({int? churchId, int? memberId, String? documentNumber}) async =>
      response;

  @override
  Future<void> respondAssignment({required String token, required String decision, String? reason}) async =>
      decisions.add(decision);

  @override
  Future<DailyVerseUploadedVideo> uploadVideo({
    required String token,
    required DailyVerseVideoFile file,
    required void Function(double progress) onProgress,
  }) async {
    onProgress(1);
    return DailyVerseUploadedVideo(path: 'v.mp4', originalName: file.name, mimeType: file.mimeType, sizeBytes: file.sizeBytes);
  }

  @override
  Future<DailyVerse> submitVerse({required String token, required Map<String, dynamic> data}) async {
    if (submitError != null) throw submitError!;
    sent = data;
    return const DailyVerse(
      id: 7,
      verseText: 'Jehová es mi pastor; nada me faltará.',
      referenceBook: 'PSA',
      referenceChapter: 23,
      referenceVerses: '1',
      formattedReference: 'Salmos 23:1',
      bibleVersion: 'RVR1960',
    );
  }

  @override
  Future<DailyVerseToday> getToday({
    int? churchId,
    int? memberId,
    String? documentNumber,
    bool forceRefresh = false,
  }) async =>
      const DailyVerseToday(enabled: true, source: 'none', date: '2026-12-19');

  @override
  Future<void> cacheEngagement({
    int? churchId,
    int? memberId,
    String? documentNumber,
    required DailyVerseEngagementSummary engagement,
  }) async {}

  @override
  Future<void> recordView(RecordDailyVerseViewParams params) async {}
}

/// An assignment for the 19th of December in [status].
DailyVerseMyAssignmentResponse assignmentResponse(String status) => DailyVerseMyAssignmentResponse(
      hasAssignment: true,
      assignment: DailyVerseMyAssignment(
        id: 42,
        assignedDate: '2026-12-19',
        status: status,
        statusLabel: status,
        token: 'token_42',
        tokenPurpose: status == 'notified' ? 'respond' : 'content',
        responseDeadlineAt: '2026-12-17T20:00:00-05:00',
        uploadDeadlineAt: '2026-12-18T18:00:00-05:00',
        changesRequestedReason: status == 'changes_requested' ? 'El video tiene ruido de fondo.' : null,
        memberName: 'Juan José Caicedo',
        churchName: 'IUMEC Guachené Luz y Verdad',
      ),
      config: const DailyVerseConfig(bibleBooks: [BibleBookOption(value: 'PSA', label: 'Salmos')]),
    );

/// A draft that meets every rule of the default settings.
const validDraft = DailyVerseDraft(
  verseText: 'Jehová es mi pastor; nada me faltará.',
  book: 'PSA',
  chapter: '23',
  verses: '1-3',
  guidelinesConfirmed: true,
);
