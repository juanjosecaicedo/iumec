import 'dart:io';
import 'package:video_player/video_player.dart';

VideoPlayerController createPlatformDailyVerseVideoController({
  required String networkUrl,
  String? cachedLocalPath,
}) {
  if (cachedLocalPath != null && cachedLocalPath.trim().isNotEmpty) {
    try {
      final file = File(cachedLocalPath);
      if (file.existsSync() && file.lengthSync() > 1024) {
        return VideoPlayerController.file(file);
      }
    } catch (_) {}
  }
  return VideoPlayerController.networkUrl(Uri.parse(networkUrl));
}
