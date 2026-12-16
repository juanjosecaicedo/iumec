import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
import '../../../domain/entities/daily_verse_video.dart';

final _picker = ImagePicker();

/// Recording needs a camera the picker can use (phones and tablets).
bool get canRecordVideo => _picker.supportsImageSource(ImageSource.camera);

/// Records or picks a video and reads its length, as the web reads the
/// file's metadata before uploading.
Future<DailyVerseVideoFile?> pickDailyVerseVideo({required bool record, required int maxSeconds}) async {
  final file = await _picker.pickVideo(
    source: record ? ImageSource.camera : ImageSource.gallery,
    maxDuration: Duration(seconds: maxSeconds),
  );
  if (file == null) return null;
  final name = file.name.contains('.') ? file.name : '${file.name}.mp4';
  final ext = name.split('.').last.toLowerCase();
  return DailyVerseVideoFile(
    name: name,
    mimeType: file.mimeType ?? _mimeOf(ext),
    sizeBytes: await file.length(),
    path: file.path,
    openRead: file.openRead,
    durationSeconds: await _durationOf(file.path),
  );
}

String _mimeOf(String ext) => switch (ext) {
      'mov' => 'video/quicktime',
      'webm' => 'video/webm',
      'm4v' => 'video/x-m4v',
      _ => 'video/mp4',
    };

Future<int?> _durationOf(String path) async {
  final controller = kIsWeb ? VideoPlayerController.networkUrl(Uri.parse(path)) : VideoPlayerController.file(File(path));
  try {
    await controller.initialize().timeout(const Duration(seconds: 10));
    final seconds = controller.value.duration.inMilliseconds / 1000;
    return seconds <= 0 ? null : seconds.ceil();
  } catch (_) {
    return null;
  } finally {
    await controller.dispose();
  }
}
