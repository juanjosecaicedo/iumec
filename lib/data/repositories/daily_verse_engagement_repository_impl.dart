import 'package:injectable/injectable.dart';
import '../../domain/entities/daily_verse_engagement.dart';
import '../../domain/entities/my_daily_verse.dart';
import '../../domain/repositories/daily_verse_engagement_repository.dart';
import '../sources/remote/daily_verse_engagement_remote_data_source.dart';

@LazySingleton(as: DailyVerseEngagementRepository)
class DailyVerseEngagementRepositoryImpl implements DailyVerseEngagementRepository {
  final DailyVerseEngagementRemoteDataSource _remote;

  const DailyVerseEngagementRepositoryImpl(this._remote);

  @override
  Future<DailyVerseEngagementSummary> getSummary(int verseId, DailyVerseViewer viewer) =>
      _remote.getSummary(verseId, viewer);

  @override
  Future<DailyVerseEngagementSummary> setReaction(
    int verseId,
    DailyVerseViewer viewer,
    String? reaction,
  ) =>
      _remote.setReaction(verseId, viewer, reaction);

  @override
  Future<DailyVerseEngagementSummary> share(int verseId, DailyVerseViewer viewer) =>
      _remote.share(verseId, viewer);

  @override
  Future<DailyVerseCommentPage> getComments(
    int verseId,
    DailyVerseViewer viewer, {
    int page = 1,
  }) =>
      _remote.getComments(verseId, viewer, page);

  @override
  Future<DailyVerseComment> addComment(
    int verseId,
    DailyVerseViewer viewer, {
    required String body,
    String? authorName,
  }) =>
      _remote.addComment(verseId, viewer, body, authorName);

  @override
  Future<void> deleteComment(int verseId, int commentId, DailyVerseViewer viewer) =>
      _remote.deleteComment(verseId, commentId, viewer);

  @override
  Future<MyDailyVersesPage> getMine({
    int? memberId,
    String? documentNumber,
    int page = 1,
  }) =>
      _remote.getMine(memberId, documentNumber, page);
}
