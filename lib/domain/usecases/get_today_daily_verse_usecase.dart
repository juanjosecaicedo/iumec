import 'package:injectable/injectable.dart';
import '../entities/daily_verse.dart';
import '../repositories/daily_verse_repository.dart';

class GetTodayDailyVerseParams {
  final int? churchId;
  final int? memberId;
  final String? documentNumber;

  /// Ask the server even if the copy stored on the device is still fresh.
  final bool forceRefresh;

  const GetTodayDailyVerseParams({
    this.churchId,
    this.memberId,
    this.documentNumber,
    this.forceRefresh = false,
  });
}

@lazySingleton
class GetTodayDailyVerseUseCase {
  final DailyVerseRepository _repository;

  const GetTodayDailyVerseUseCase(this._repository);

  Future<DailyVerseToday> call([
    GetTodayDailyVerseParams params = const GetTodayDailyVerseParams(),
  ]) {
    return _repository.getToday(
      churchId: params.churchId,
      memberId: params.memberId,
      documentNumber: params.documentNumber,
      forceRefresh: params.forceRefresh,
    );
  }
}

