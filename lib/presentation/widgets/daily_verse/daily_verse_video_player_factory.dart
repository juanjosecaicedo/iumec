import 'package:video_player/video_player.dart';
import 'daily_verse_video_player_factory_mobile.dart'
    if (dart.library.js_interop) 'daily_verse_video_player_factory_web.dart';

VideoPlayerController createDailyVerseVideoController({
  required String networkUrl,
  String? cachedLocalPath,
}) {
  return createPlatformDailyVerseVideoController(
    networkUrl: networkUrl,
    cachedLocalPath: cachedLocalPath,
  );
}

