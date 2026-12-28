import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/utils/media_cache_key.dart';

/// A frame of the verse's video, as a square.
class DailyVerseVideoThumb extends StatelessWidget {
  final String? url;
  const DailyVerseVideoThumb({super.key, required this.url});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final link = url?.trim() ?? '';
    final empty = ColoredBox(color: cs.surfaceContainerHighest);
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox.square(
        dimension: 56,
        child: link.isEmpty
            ? empty
            : CachedNetworkImage(
                imageUrl: link,
                // Signed S3 link: same file, new signature now and then.
                cacheKey: stableMediaCacheKey(link),
                fit: BoxFit.cover,
                placeholder: (_, _) => empty,
                errorWidget: (_, _, _) => empty,
              ),
      ),
    );
  }
}
