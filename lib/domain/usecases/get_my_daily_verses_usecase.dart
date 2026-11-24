import 'package:injectable/injectable.dart';
import '../entities/my_daily_verse.dart';
import '../repositories/daily_verse_engagement_repository.dart';

@lazySingleton
class GetMyDailyVersesUseCase {
  final DailyVerseEngagementRepository _repository;

  const GetMyDailyVersesUseCase(this._repository);

  Future<MyDailyVersesPage> call({int? memberId, String? documentNumber, int page = 1}) =>
      _repository.getMine(memberId: memberId, documentNumber: documentNumber, page: page);
}
