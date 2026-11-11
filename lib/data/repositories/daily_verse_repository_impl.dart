import 'package:injectable/injectable.dart';
import '../../domain/entities/daily_verse.dart';
import '../../domain/repositories/daily_verse_repository.dart';
import '../sources/remote/daily_verse_remote_data_source.dart';

@LazySingleton(as: DailyVerseRepository)
class DailyVerseRepositoryImpl implements DailyVerseRepository {
  final DailyVerseRemoteDataSource _remote;

  const DailyVerseRepositoryImpl(this._remote);

  @override
  Future<DailyVerseToday> getToday({
    int? churchId,
    int? memberId,
    String? documentNumber,
  }) {
    return _remote.getToday(
      churchId: churchId,
      memberId: memberId,
      documentNumber: documentNumber,
    );
  }

  @override
  Future<void> recordView(RecordDailyVerseViewParams params) {
    return _remote.recordView(params);
  }
}

