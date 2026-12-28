import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/cache/avatar_cache_manager.dart';

/// Warms the pictures of a list before they are drawn, at the size they are
/// drawn, so opening the chats or a ranking shows them at once instead of
/// the initials first. Each URL is warmed once per app run.
void precacheAvatars(BuildContext context, Iterable<String?> urls, double size) {
  final width = (size * MediaQuery.devicePixelRatioOf(context)).round();
  for (final url in urls) {
    if (url == null || url.isEmpty || !_warmed.add('$width|$url')) continue;
    final provider = ResizeImage(
      CachedNetworkImageProvider(
        url,
        cacheKey: AvatarCacheManager.keyFor(url),
        cacheManager: AvatarCacheManager.instance,
      ),
      width: width,
    );
    precacheImage(provider, context, onError: (_, _) {});
  }
}

final _warmed = <String>{};
