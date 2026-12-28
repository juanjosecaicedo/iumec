import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/utils/media_cache_key.dart';

/// A frame of the verse's video, upright like the video, with the play sign.
class DailyVerseVideoThumb extends StatelessWidget {
  final String? url;
  const DailyVerseVideoThumb({super.key, required this.url});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final link = url?.trim() ?? '';
    final empty = ColoredBox(color: cs.surfaceContainerHighest);
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: 48,
        height: 64,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (link.isEmpty)
              empty
            else
              CachedNetworkImage(
                imageUrl: link,
                // Signed S3 link: same file, new signature now and then.
                cacheKey: stableMediaCacheKey(link),
                fit: BoxFit.cover,
                placeholder: (_, _) => empty,
                errorWidget: (_, _, _) => empty,
              ),
            Center(
              child: DecoratedBox(
                decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.5), shape: BoxShape.circle),
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(Icons.play_arrow_rounded, size: 16, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
