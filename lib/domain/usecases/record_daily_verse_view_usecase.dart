import 'package:injectable/injectable.dart';
import '../entities/daily_verse.dart';
import '../repositories/daily_verse_repository.dart';

@lazySingleton
class RecordDailyVerseViewUseCase {
  final DailyVerseRepository _repository;

  const RecordDailyVerseViewUseCase(this._repository);

  Future<void> call(RecordDailyVerseViewParams params) {
    return _repository.recordView(params);
  }
}

