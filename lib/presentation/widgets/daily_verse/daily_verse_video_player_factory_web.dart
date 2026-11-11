import 'package:video_player/video_player.dart';

VideoPlayerController createPlatformDailyVerseVideoController({
  required String networkUrl,
  String? cachedLocalPath,
}) {
  return VideoPlayerController.networkUrl(Uri.parse(networkUrl));
}

