import 'package:injectable/injectable.dart';
import '../../domain/entities/daily_verse.dart';
import '../../domain/entities/daily_verse_my_assignment.dart';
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

  @override
  Future<DailyVerseMyAssignmentResponse> getMyAssignment({
    int? churchId,
    int? memberId,
    String? documentNumber,
  }) {
    return _remote.getMyAssignment(
      churchId: churchId,
      memberId: memberId,
      documentNumber: documentNumber,
    );
  }

  @override
  Future<void> respondAssignment({
    required String token,
    required String decision,
    String? reason,
  }) {
    return _remote.respondAssignment(
      token: token,
      decision: decision,
      reason: reason,
    );
  }

  @override
  Future<Map<String, dynamic>> uploadVideoFile({
    required String token,
    required String filePath,
  }) {
    return _remote.uploadVideoFile(
      token: token,
      filePath: filePath,
    );
  }

  @override
  Future<DailyVerse> submitVerse({
    required String token,
    required Map<String, dynamic> data,
  }) {
    return _remote.submitVerse(
      token: token,
      data: data,
    );
  }
}

