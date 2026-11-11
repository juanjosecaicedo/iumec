import 'package:flutter/foundation.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:injectable/injectable.dart';
import '../../../domain/repositories/daily_verse_video_cache.dart';

@LazySingleton(as: DailyVerseVideoCache)
class DailyVerseVideoCacheImpl implements DailyVerseVideoCache {
  const DailyVerseVideoCacheImpl();

  String _stableKey(String videoUrl) {
    final uri = Uri.tryParse(videoUrl);
    if (uri == null || !uri.hasScheme || uri.path.isEmpty) {
      return videoUrl;
    }
    return '${uri.scheme}://${uri.host}${uri.path}';
  }

  @override
  Future<String?> getCachedVideoPath(String videoUrl) async {
    if (kIsWeb || videoUrl.trim().isEmpty) return null;
    try {
      final file = await DefaultCacheManager().getSingleFile(
        videoUrl,
        key: _stableKey(videoUrl),
      );
      return file.path;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> prefetchVideo(String videoUrl) async {
    if (kIsWeb || videoUrl.trim().isEmpty) return;
    try {
      final key = _stableKey(videoUrl);
      final existing = await DefaultCacheManager().getFileFromCache(key);
      if (existing != null) return;
      await DefaultCacheManager().downloadFile(videoUrl, key: key);
    } catch (_) {
      // Best-effort background prefetch; never block story viewing
    }
  }
}

