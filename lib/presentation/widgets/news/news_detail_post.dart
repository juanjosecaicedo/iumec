import 'package:material_ui/material_ui.dart';
import '../../../core/cache/news_image_cache.dart';
import '../../../design_system.dart';
import '../../../domain/entities/news.dart';
import '../worship/chat/worship_chat_image_viewer.dart';
import 'news_author_row.dart';
import 'news_engagement_bar.dart';
import 'news_html.dart';
import 'news_photo.dart';

/// The whole entry as a post: who published it, picture, actions and text.
class NewsDetailPost extends StatelessWidget {
  final News news;
  final VoidCallback onComment;

  const NewsDetailPost({super.key, required this.news, required this.onComment});

  @override
  Widget build(BuildContext context) {
    final image = news.imageUrl;
    final hasImage = image != null && image.isNotEmpty;
    final bar = NewsEngagementBar(news: news, onComment: onComment);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 12), child: NewsAuthorRow(news: news)),
        if (hasImage) ...[
          NewsPhoto(
            news: news,
            url: image,
            onTap: () => openWorshipChatImage(
              context,
              image,
              news.title,
              picture: NewsImageCache.provider(image),
            ),
          ),
          bar,
        ],
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
          child: Text(news.title, style: LuminaFaithDesignSystem.titleText(22, height: 1.28)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: NewsHtml(html: news.content),
        ),
        if (!hasImage) bar,
      ],
    );
  }
}
