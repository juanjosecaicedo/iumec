import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/di/injection.dart';
import '../../../core/utils/home_formatters.dart';
import '../../../design_system.dart';
import '../../../domain/entities/news.dart';
import '../../providers/news_detail_provider.dart';
import '../../screens/news/news_detail_screen.dart';
import 'home_featured_news_banner.dart';

class HomeFeaturedNewsCard extends StatelessWidget {
  final News news;
  const HomeFeaturedNewsCard({super.key, required this.news});

  @override
  Widget build(BuildContext context) {
    final plainSnippet = extractPlainText(news.content);

    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ChangeNotifierProvider(
            create: (_) => sl<NewsDetailProvider>(),
            child: NewsDetailScreen(newsId: news.id, initialNews: news),
          ),
        ),
      ),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          color: LuminaFaithDesignSystem.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: LuminaFaithDesignSystem.cardBorderColor),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HomeFeaturedNewsBanner(
              category: news.category,
              publishedAt: news.publishedAt,
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    news.title,
                    style: LuminaFaithDesignSystem.bodyLg.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 13.5,
                      color: LuminaFaithDesignSystem.onBackground,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (plainSnippet.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      plainSnippet,
                      style: LuminaFaithDesignSystem.bodySm.copyWith(
                        color: LuminaFaithDesignSystem.secondary,
                        fontSize: 11,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

