import 'package:cached_network_image/cached_network_image.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/media_cache_key.dart';
import '../../../domain/entities/daily_verse.dart';

class DailyVerseHomeCardFooter extends StatelessWidget {
  final DailyVerse verse;

  const DailyVerseHomeCardFooter({super.key, required this.verse});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textColor = cs.onSurface;
    final hasThumb = verse.thumbnailUrl != null && verse.thumbnailUrl!.trim().isNotEmpty;

    return Row(
      children: [
        if (hasThumb) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              width: 34,
              height: 34,
              child: CachedNetworkImage(
                imageUrl: verse.thumbnailUrl!,
                // Signed S3 link: same file, new signature on every response.
                cacheKey: stableMediaCacheKey(verse.thumbnailUrl!),
                fit: BoxFit.cover,
                errorWidget: (_, _, _) => Container(
                  color: textColor.withValues(alpha: 0.15),
                  child: Icon(LucideIcons.video, size: 14, color: textColor),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (verse.memberName != null && verse.memberName!.trim().isNotEmpty)
                Text(
                  verse.memberName!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: textColor, fontSize: 12, fontWeight: FontWeight.w600),
                ),
              if (verse.memberChurchName != null && verse.memberChurchName!.trim().isNotEmpty)
                Text(
                  verse.memberChurchName!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: cs.onSurfaceVariant, fontSize: 11),
                ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: cs.outline),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.tr(verse.hasVideo ? 'Ver historia' : 'Leer historia'),
                style: TextStyle(color: textColor, fontSize: 12, fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 4),
              Icon(LucideIcons.chevronRight, size: 14, color: textColor),
            ],
          ),
        ),
      ],
    );
  }
}
