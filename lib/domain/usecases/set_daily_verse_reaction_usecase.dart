import 'package:injectable/injectable.dart';
import '../entities/daily_verse_engagement.dart';
import '../repositories/daily_verse_engagement_repository.dart';

@lazySingleton
class SetDailyVerseReactionUseCase {
  final DailyVerseEngagementRepository _repository;

  const SetDailyVerseReactionUseCase(this._repository);

  Future<DailyVerseEngagementSummary> call(int verseId, DailyVerseViewer viewer, String? reaction) =>
      _repository.setReaction(verseId, viewer, reaction);
}
