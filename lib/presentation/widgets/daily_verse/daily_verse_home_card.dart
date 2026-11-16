import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../design_system.dart';
import '../../../domain/entities/daily_verse.dart';
import 'daily_verse_theme_helper.dart';

import '../../../core/l10n/app_strings.dart';
class DailyVerseHomeCard extends StatelessWidget {
  final DailyVerseToday? today;
  final bool isLoading;
  final String? error;
  final VoidCallback onRetry;
  final ValueChanged<DailyVerseToday> onOpenStory;

  const DailyVerseHomeCard({
    super.key,
    required this.today,
    required this.isLoading,
    required this.error,
    required this.onRetry,
    required this.onOpenStory,
  });

  @override
  Widget build(BuildContext context) {
    if (today != null && today!.isOptedOut) {
      return const SizedBox.shrink();
    }

    if (isLoading && today == null) {
      return _buildLoadingCard(context);
    }

    if (error != null && today == null) {
      return _buildErrorCard(context, error!);
    }

    if (today != null && !today!.hasVerse) {
      return _buildEmptyCard(context);
    }

    if (today == null || today!.verse == null) {
      return const SizedBox.shrink();
    }

    return _buildVerseCard(context, today!, today!.verse!);
  }

  Widget _buildLoadingCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 120,
            height: 20,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            height: 16,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: 220,
            height: 16,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorCard(BuildContext context, String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: LuminaFaithDesignSystem.errorContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              LucideIcons.bookOpen,
              color: LuminaFaithDesignSystem.error,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('Versículo del día'),
                  style: Theme.of(context).textTheme.labelMedium!.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  message,
                  style: Theme.of(context).textTheme.bodySmall!.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onRetry,
            child: Text(
              context.tr('Reintentar'),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
                color: LuminaFaithDesignSystem.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: LuminaFaithDesignSystem.primaryContainer.withValues(
                alpha: 0.14,
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              LucideIcons.bookOpen,
              color: LuminaFaithDesignSystem.primary,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('Versículo del día'),
                  style: Theme.of(context).textTheme.labelMedium!.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  context.tr('Sin versículo programado para hoy.'),
                  style: Theme.of(context).textTheme.bodySmall!.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVerseCard(
    BuildContext context,
    DailyVerseToday state,
    DailyVerse verse,
  ) {
    final textColor = DailyVerseThemeHelper.parseHexColor(
      verse.themeTextColor,
      fallback: Colors.white,
    );
    final align = DailyVerseThemeHelper.resolveTextAlign(verse.themeAlignment);
    final crossAlign = DailyVerseThemeHelper.resolveCrossAxisAlignment(
      verse.themeAlignment,
    );
    final verseStyle = DailyVerseThemeHelper.resolveVerseTextStyle(
      fontKey: verse.themeFont,
      color: textColor,
      fontSize: 16.5,
      fontWeight: FontWeight.w600,
      height: 1.4,
    );

    final durationLabel = verse.videoDurationSeconds != null
        ? '${verse.videoDurationSeconds}s'
        : null;

    return InkWell(
      onTap: () => onOpenStory(state),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: double.infinity,
        decoration:
            DailyVerseThemeHelper.buildBackgroundDecoration(
              verse,
              borderRadius: BorderRadius.circular(20),
            ).copyWith(
              boxShadow: [
                BoxShadow(
                  color: DailyVerseThemeHelper.parseHexColor(
                    verse.themeBackgroundColor,
                  ).withValues(alpha: 0.22),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: crossAlign,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: textColor.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: textColor.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(LucideIcons.bookOpen, size: 13, color: textColor),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            state.isPlanB
                                ? 'Versículo destacado'
                                : 'Versículo del día',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: textColor,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                if (verse.hasVideo)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: textColor.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(LucideIcons.play, size: 12, color: textColor),
                        const SizedBox(width: 4),
                        Text(
                          durationLabel != null
                              ? 'Video $durationLabel'
                              : 'Video',
                          style: TextStyle(
                            color: textColor,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: Text(
                '“${verse.verseText}”',
                textAlign: align,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: verseStyle,
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: Text(
                verse.displayReference,
                textAlign: align,
                style: TextStyle(
                  color: textColor.withValues(alpha: 0.9),
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                if (verse.thumbnailUrl != null &&
                    verse.thumbnailUrl!.trim().isNotEmpty) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(
                      width: 34,
                      height: 34,
                      child: CachedNetworkImage(
                        imageUrl: verse.thumbnailUrl!,
                        fit: BoxFit.cover,
                        errorWidget: (_, _, _) => Container(
                          color: textColor.withValues(alpha: 0.15),
                          child: Icon(
                            LucideIcons.video,
                            size: 14,
                            color: textColor,
                          ),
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
                      if (verse.memberName != null &&
                          verse.memberName!.trim().isNotEmpty)
                        Text(
                          verse.memberName!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: textColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      if (verse.memberChurchName != null &&
                          verse.memberChurchName!.trim().isNotEmpty)
                        Text(
                          verse.memberChurchName!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: textColor.withValues(alpha: 0.8),
                            fontSize: 11,
                          ),
                        ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: textColor.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: textColor.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        context.tr(
                          verse.hasVideo ? 'Ver historia' : 'Leer historia',
                        ),
                        style: TextStyle(
                          color: textColor,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        LucideIcons.chevronRight,
                        size: 14,
                        color: textColor,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
