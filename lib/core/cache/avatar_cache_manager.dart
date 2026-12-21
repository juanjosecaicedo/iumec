import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import '../utils/media_cache_key.dart';

/// The one cache for member pictures (photos and the avatar pack), apart from
/// the app's other media so avatars are never pushed out by videos.
///
/// Strategy: a picture's URL changes whenever it changes (each upload gets a
/// new file name; pack avatars never change), so a cached file is kept for a
/// long time and never revalidated. When the member picks a new picture, the
/// old URL is evicted and the new one is stored at once (see MemberAvatarCache).
class AvatarCacheManager extends CacheManager with ImageCacheManager {
  static const key = 'memberAvatars';

  static final AvatarCacheManager instance = AvatarCacheManager._();

  AvatarCacheManager._()
      : super(Config(
          key,
          stalePeriod: const Duration(days: 90),
          maxNrOfCacheObjects: 600,
        ));

  /// The key every widget and the cache service use for [url].
  static String keyFor(String url) => stableMediaCacheKey(url);
}
