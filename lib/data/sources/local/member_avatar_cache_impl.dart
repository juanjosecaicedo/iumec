import 'dart:typed_data';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../../core/cache/avatar_cache_manager.dart';
import '../../../domain/repositories/member_avatar_cache.dart';

@LazySingleton(as: MemberAvatarCache)
class MemberAvatarCacheImpl implements MemberAvatarCache {
  const MemberAvatarCacheImpl();

  AvatarCacheManager get _cache => AvatarCacheManager.instance;

  @override
  Future<void> replace({String? previousUrl, String? currentUrl, Uint8List? bytes}) async {
    try {
      if (previousUrl != null && previousUrl.isNotEmpty && previousUrl != currentUrl) {
        // Drops the file and the decoded image held in memory.
        await CachedNetworkImage.evictFromCache(
          previousUrl,
          cacheKey: AvatarCacheManager.keyFor(previousUrl),
          cacheManager: _cache,
        );
      }
      if (currentUrl == null || currentUrl.isEmpty) return;
      final key = AvatarCacheManager.keyFor(currentUrl);
      if (bytes != null && !kIsWeb) {
        await _cache.putFile(currentUrl, bytes, key: key, fileExtension: _extension(currentUrl));
      } else {
        await _cache.downloadFile(currentUrl, key: key);
      }
    } catch (_) {
      // The picture is fetched again when shown; a cache failure changes nothing.
    }
  }

  @override
  Future<void> warm(Iterable<String> urls) async {
    for (final url in urls.where((u) => u.isNotEmpty)) {
      final key = AvatarCacheManager.keyFor(url);
      try {
        if (await _cache.getFileFromCache(key) == null) {
          await _cache.downloadFile(url, key: key);
        }
      } catch (_) {}
    }
  }

  String _extension(String url) {
    final path = Uri.tryParse(url)?.path ?? '';
    final dot = path.lastIndexOf('.');
    return dot == -1 ? 'png' : path.substring(dot + 1);
  }
}
