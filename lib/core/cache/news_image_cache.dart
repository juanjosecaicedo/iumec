import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import '../utils/media_cache_key.dart';

/// The pictures of the news, kept on the phone apart from the app's other media
/// so that a video or an avatar never pushes them out.
///
/// Strategy:
/// - The API signs each link again from time to time, so a file is known by its
///   path: one download, whatever the signature.
/// - The original is stored once and decoded at the width of the post, which
///   takes far less memory. The full-screen viewer uses that same file.
/// - The next few pictures are downloaded before the member reaches them.
/// - 150 pictures at most; those not seen for 30 days are deleted.
///
/// On the web the browser keeps the files itself, following the API's headers.
class NewsImageCache {
  NewsImageCache._();

  static const _name = 'newsImages';
  static const ahead = 3;

  static BaseCacheManager _files = _NewsFiles();
  static final _asked = <String>{};

  @visibleForTesting
  static set files(BaseCacheManager value) {
    _files = value;
    _asked.clear();
  }

  static String keyFor(String url) => stableMediaCacheKey(url);

  /// The picture at its own size, or decoded [width] physical pixels wide.
  static ImageProvider provider(String url, {int? width}) {
    final ImageProvider picture = kIsWeb
        ? NetworkImage(url, webHtmlElementStrategy: WebHtmlElementStrategy.fallback)
        : CachedNetworkImageProvider(url, cacheKey: keyFor(url), cacheManager: _files);
    return width == null || kIsWeb ? picture : ResizeImage(picture, width: width);
  }

  /// Downloads what is not on the phone yet, one by one. Asked again for the
  /// same picture, it does nothing; one that fails is tried when it is shown.
  static Future<void> warm(Iterable<String?> urls) async {
    if (kIsWeb) return;
    for (final url in urls.whereType<String>().where((u) => u.isNotEmpty)) {
      final key = keyFor(url);
      if (!_asked.add(key)) continue;
      try {
        if (await _files.getFileFromCache(key) == null) await _files.downloadFile(url, key: key);
      } catch (_) {
        _asked.remove(key);
      }
    }
  }
}

class _NewsFiles extends CacheManager with ImageCacheManager {
  _NewsFiles()
    : super(Config(NewsImageCache._name, stalePeriod: const Duration(days: 30), maxNrOfCacheObjects: 150));
}
