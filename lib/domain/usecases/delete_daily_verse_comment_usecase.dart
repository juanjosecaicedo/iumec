import 'package:injectable/injectable.dart';
import '../entities/daily_verse_engagement.dart';
import '../repositories/daily_verse_engagement_repository.dart';

@lazySingleton
class DeleteDailyVerseCommentUseCase {
  final DailyVerseEngagementRepository _repository;

  const DeleteDailyVerseCommentUseCase(this._repository);

  Future<void> call(int verseId, int commentId, DailyVerseViewer viewer) =>
      _repository.deleteComment(verseId, commentId, viewer);
}
