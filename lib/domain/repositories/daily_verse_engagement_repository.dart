import '../entities/daily_verse_engagement.dart';
import '../entities/my_daily_verse.dart';

abstract class DailyVerseEngagementRepository {
  Future<DailyVerseEngagementSummary> getSummary(int verseId, DailyVerseViewer viewer);

  /// Sets the viewer's reaction, or removes it when [reaction] is null.
  Future<DailyVerseEngagementSummary> setReaction(
    int verseId,
    DailyVerseViewer viewer,
    String? reaction,
  );

  /// Counts one more share of the verse.
  Future<DailyVerseEngagementSummary> share(int verseId, DailyVerseViewer viewer);

  Future<DailyVerseCommentPage> getComments(
    int verseId,
    DailyVerseViewer viewer, {
    int page = 1,
  });

  Future<DailyVerseComment> addComment(
    int verseId,
    DailyVerseViewer viewer, {
    required String body,
    String? authorName,
  });

  Future<void> deleteComment(int verseId, int commentId, DailyVerseViewer viewer);

  Future<MyDailyVersesPage> getMine({
    int? memberId,
    String? documentNumber,
    int page = 1,
  });
}
