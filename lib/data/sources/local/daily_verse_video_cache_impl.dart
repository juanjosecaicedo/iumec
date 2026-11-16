import 'package:flutter/foundation.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:injectable/injectable.dart';
import '../../../domain/repositories/daily_verse_video_cache.dart';

@LazySingleton(as: DailyVerseVideoCache)
class DailyVerseVideoCacheImpl implements DailyVerseVideoCache {
  static final Set<String> _inFlightPrefetches = <String>{};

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
      // Non-blocking cache lookup: if not yet cached, return null so the player
      // streams immediately via networkUrl instead of waiting for 100% download.
      final cached = await DefaultCacheManager().getFileFromCache(
        _stableKey(videoUrl),
      );
      if (cached != null && cached.file.existsSync()) {
        return cached.file.path;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> prefetchVideo(String videoUrl) async {
    if (kIsWeb || videoUrl.trim().isEmpty) return;
    final key = _stableKey(videoUrl);
    if (_inFlightPrefetches.contains(key)) return;
    _inFlightPrefetches.add(key);
    try {
      final existing = await DefaultCacheManager().getFileFromCache(key);
      if (existing != null && existing.file.existsSync()) return;
      await DefaultCacheManager().downloadFile(videoUrl, key: key);
    } catch (_) {
      // Best-effort background prefetch; never block story viewing
    } finally {
      _inFlightPrefetches.remove(key);
    }
  }
}

