import 'package:material_ui/material_ui.dart';
import '../../core/utils/home_formatters.dart';
import '../../design_system.dart';
import '../../domain/entities/news.dart';
import 'news/news_author_row.dart';
import 'news/news_engagement_bar.dart';
import 'news/news_image.dart';

/// A news entry in the feed.
class NewsCard extends StatelessWidget {
  final News news;
  final VoidCallback onTap;
  final VoidCallback onComment;

  const NewsCard({super.key, required this.news, required this.onTap, required this.onComment});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = extractPlainText(news.content);
    final image = news.imageUrl;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
        border: Border.all(color: cs.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: onTap,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        NewsAuthorRow(news: news),
                        const SizedBox(height: 14),
                        Text(
                          news.title,
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700, height: 1.3),
                        ),
                        if (text.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            text,
                            maxLines: 4,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 15, height: 1.5),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (image != null && image.isNotEmpty) NewsImage(url: image),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: NewsEngagementBar(news: news, onComment: onComment),
            ),
          ],
        ),
      ),
    );
  }
}
