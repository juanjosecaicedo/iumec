import 'package:injectable/injectable.dart';
import '../entities/daily_verse_engagement.dart';
import '../repositories/daily_verse_engagement_repository.dart';

@lazySingleton
class AddDailyVerseCommentUseCase {
  final DailyVerseEngagementRepository _repository;

  const AddDailyVerseCommentUseCase(this._repository);

  Future<DailyVerseComment> call(
    int verseId,
    DailyVerseViewer viewer, {
    required String body,
    String? authorName,
  }) =>
      _repository.addComment(verseId, viewer, body: body, authorName: authorName);
}
