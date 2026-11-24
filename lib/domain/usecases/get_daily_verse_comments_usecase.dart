import 'package:injectable/injectable.dart';
import '../entities/daily_verse_engagement.dart';
import '../repositories/daily_verse_engagement_repository.dart';

@lazySingleton
class GetDailyVerseCommentsUseCase {
  final DailyVerseEngagementRepository _repository;

  const GetDailyVerseCommentsUseCase(this._repository);

  Future<DailyVerseCommentPage> call(int verseId, DailyVerseViewer viewer, {int page = 1}) =>
      _repository.getComments(verseId, viewer, page: page);
}
