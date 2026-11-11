import 'package:injectable/injectable.dart';
import '../entities/daily_verse.dart';
import '../repositories/daily_verse_repository.dart';

class GetTodayDailyVerseParams {
  final int? churchId;
  final int? memberId;
  final String? documentNumber;

  const GetTodayDailyVerseParams({
    this.churchId,
    this.memberId,
    this.documentNumber,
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
    );
  }
}

