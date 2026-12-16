import 'package:flutter/foundation.dart';
import '../../core/errors/failures.dart';
import '../../core/utils/daily_verse_draft_validator.dart';
import '../../domain/entities/daily_verse_my_assignment.dart';
import '../../domain/entities/daily_verse_video.dart';
import '../../domain/repositories/daily_verse_repository.dart';

/// The video part of the daily verse form: the same format, size and
/// duration checks as the web, then the upload with its progress.
mixin DailyVerseVideoState on ChangeNotifier {
  DailyVerseRepository get repository;
  DailyVerseConfig get config;
  String get token;
  void onVideoUploaded(DailyVerseUploadedVideo? video);
  void onVideoRemoved();
  void onAssignmentGone();

  DailyVerseVideoFile? picked;
  double? uploadProgress;

  /// Why the last picked video was refused or failed to upload.
  DailyVerseIssue? videoIssue;

  bool get uploading => uploadProgress != null && uploadProgress! < 1;

  Future<void> useVideo(DailyVerseVideoFile file) async {
    videoIssue = _check(file);
    if (videoIssue != null) {
      notifyListeners();
      return;
    }
    picked = file;
    uploadProgress = 0.01;
    onVideoUploaded(null);
    notifyListeners();
    try {
      final uploaded = await repository.uploadVideo(
        token: token,
        file: file,
        onProgress: (p) {
          uploadProgress = p;
          notifyListeners();
        },
      );
      uploadProgress = 1;
      onVideoUploaded(uploaded);
    } on GoneFailure {
      onAssignmentGone();
    } on Failure catch (f) {
      picked = null;
      uploadProgress = null;
      videoIssue = DailyVerseIssue(f.message);
    }
    notifyListeners();
  }

  void removeVideo() {
    picked = null;
    uploadProgress = null;
    onVideoRemoved();
    notifyListeners();
  }

  DailyVerseIssue? _check(DailyVerseVideoFile file) {
    if (!config.videoAllowedFormats.contains(file.extension)) {
      return DailyVerseIssue(
        'Formato de video no permitido. Usa: {formats}.',
        {'formats': config.videoAllowedFormats.join(', ')},
      );
    }
    if (file.sizeBytes > config.videoMaxSizeMb * 1024 * 1024) {
      return DailyVerseIssue('El video supera el peso máximo de {max} MB.', {'max': '${config.videoMaxSizeMb}'});
    }
    final duration = file.durationSeconds;
    if (duration != null && duration > config.videoMaxDurationSeconds) {
      return DailyVerseIssue(
        'El video supera la duración máxima de {max} segundos.',
        {'max': '${config.videoMaxDurationSeconds}'},
      );
    }
    return null;
  }
}
