import 'dart:io';
import 'package:video_player/video_player.dart';

VideoPlayerController createPlatformDailyVerseVideoController({
  required String networkUrl,
  String? cachedLocalPath,
}) {
  if (cachedLocalPath != null && cachedLocalPath.trim().isNotEmpty) {
    final file = File(cachedLocalPath);
    if (file.existsSync()) {
      return VideoPlayerController.file(file);
    }
  }
  return VideoPlayerController.networkUrl(Uri.parse(networkUrl));
}

