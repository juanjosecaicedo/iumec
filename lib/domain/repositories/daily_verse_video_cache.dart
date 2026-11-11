abstract class DailyVerseVideoCache {
  Future<String?> getCachedVideoPath(String videoUrl);

  Future<void> prefetchVideo(String videoUrl);
}

