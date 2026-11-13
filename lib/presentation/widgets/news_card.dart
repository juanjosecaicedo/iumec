import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../design_system.dart';
import '../../domain/entities/news.dart';

import '../../core/l10n/app_strings.dart';
class NewsCard extends StatelessWidget {
  final News news;
  final VoidCallback onTap;

  const NewsCard({super.key, required this.news, required this.onTap});

  static String _formatDate(DateTime? dt) {
    if (dt == null) return '';
    try {
      return DateFormat('d MMM yyyy, h:mm a', 'es_CO').format(dt);
    } catch (_) {
      return '${dt.day}/${dt.month}/${dt.year}';
    }
  }

  Color _getCategoryColor(String? cat) {
    if (cat == null) return LuminaFaithDesignSystem.primary;
    final lower = cat.toLowerCase();
    if (lower.contains('anuncio')) return const Color(0xFFE65100);
    if (lower.contains('evento')) return const Color(0xFF1565C0);
    if (lower.contains('ministerio')) return const Color(0xFF6A1B9A);
    if (lower.contains('comunidad')) return const Color(0xFF00838F);
    return LuminaFaithDesignSystem.primary;
  }

  static String _extractPlainText(String htmlOrText) {
    if (htmlOrText.isEmpty) return '';
    var text = htmlOrText;
    if (text.contains('&amp;lt;') || text.contains('&amp;gt;')) {
      text = text.replaceAll('&amp;', '&');
    }
    text = text
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&amp;', '&')
        .replaceAll('&nbsp;', ' ');
    text = text.replaceAll(RegExp(r'<[^>]*>'), ' ');
    return text.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  @override
  Widget build(BuildContext context) {
    final catColor = _getCategoryColor(news.category);
    final hasImage = news.imageUrl != null && news.imageUrl!.isNotEmpty;
    final plainContent = _extractPlainText(news.content);

    return Container(
      margin: const EdgeInsets.only(bottom: LuminaFaithDesignSystem.spaceSm),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (hasImage)
              SizedBox(
                height: 180,
                width: double.infinity,
                child: Image.network(
                  news.imageUrl!,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      color: Theme.of(context).colorScheme.surfaceContainerLow,
                      child: const Center(
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) =>
                      _buildFallbackHeader(catColor),
                ),
              )
            else
              _buildFallbackHeader(catColor),
            Padding(
              padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceSm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (news.category != null &&
                          news.category!.isNotEmpty) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: catColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(
                              LuminaFaithDesignSystem.radiusFull,
                            ),
                          ),
                          child: Text(
                            news.category!,
                            style: Theme.of(context).textTheme.labelMedium!.copyWith(
                              color: catColor,
                              fontWeight: FontWeight.w700,
                              fontSize: 11,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      if (news.churchName != null &&
                          news.churchName!.isNotEmpty) ...[
                        Expanded(
                          child: Row(
                            children: [
                              Icon(
                                LucideIcons.church,
                                size: 13,
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  news.churchName!,
                                  style: Theme.of(context).textTheme.bodySmall!
                                      .copyWith(
                                        color:
                                            Theme.of(context).colorScheme.onSurfaceVariant,
                                        fontSize: 12,
                                      ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    news.title,
                    style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                      height: 1.25,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (plainContent.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      plainContent,
                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontSize: 13.5,
                        height: 1.4,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.access_time_outlined,
                            size: 14,
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _formatDate(news.publishedAt ?? news.createdAt),
                            style: Theme.of(context).textTheme.bodySmall!.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Text(
                            context.tr('Leer más'),
                            style: Theme.of(context).textTheme.labelMedium!.copyWith(
                              color: LuminaFaithDesignSystem.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 2),
                          const Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 12,
                            color: LuminaFaithDesignSystem.primary,
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFallbackHeader(Color accentColor) {
    return Container(
      height: 90,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            accentColor.withValues(alpha: 0.15),
            accentColor.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(
            LucideIcons.newspaper,
            size: 38,
            color: accentColor.withValues(alpha: 0.7),
          ),
          Icon(
            Icons.church_outlined,
            size: 28,
            color: accentColor.withValues(alpha: 0.3),
          ),
        ],
      ),
    );
  }
}
