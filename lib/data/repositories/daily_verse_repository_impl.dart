import 'package:injectable/injectable.dart';
import '../../domain/entities/daily_verse.dart';
import '../../domain/entities/daily_verse_my_assignment.dart';
import '../../domain/repositories/daily_verse_repository.dart';
import '../../domain/entities/daily_verse_video.dart';
import '../sources/remote/daily_verse_content_remote_data_source.dart';
import '../sources/remote/daily_verse_remote_data_source.dart';
import '../sources/remote/daily_verse_video_uploader.dart';

@LazySingleton(as: DailyVerseRepository)
class DailyVerseRepositoryImpl implements DailyVerseRepository {
  final DailyVerseRemoteDataSource _remote;
  final DailyVerseContentRemoteDataSource _content;
  final DailyVerseVideoUploader _uploader;

  const DailyVerseRepositoryImpl(this._remote, this._content, this._uploader);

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
    return _content.respond(token: token, decision: decision, reason: reason);
  }

  @override
  Future<DailyVerseUploadedVideo> uploadVideo({
    required String token,
    required DailyVerseVideoFile file,
    required void Function(double progress) onProgress,
  }) {
    return _uploader.upload(token: token, file: file, onProgress: onProgress);
  }

  @override
  Future<DailyVerse> submitVerse({
    required String token,
    required Map<String, dynamic> data,
  }) {
    return _content.submit(token: token, data: data);
  }
}
