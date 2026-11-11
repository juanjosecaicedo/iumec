import 'package:injectable/injectable.dart';
import '../repositories/daily_verse_video_cache.dart';

@lazySingleton
class GetCachedDailyVerseVideoUseCase {
  final DailyVerseVideoCache _cache;

  const GetCachedDailyVerseVideoUseCase(this._cache);

  Future<String?> call(String videoUrl, {bool prefetchOnly = false}) async {
    if (prefetchOnly) {
      await _cache.prefetchVideo(videoUrl);
      return null;
    }
    return _cache.getCachedVideoPath(videoUrl);
  }
}

