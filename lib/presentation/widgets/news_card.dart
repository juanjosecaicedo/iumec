import 'package:material_ui/material_ui.dart';
import '../../design_system.dart';
import '../../domain/entities/news.dart';
import 'news/news_author_row.dart';
import 'news/news_engagement_bar.dart';
import 'news/news_photo.dart';
import 'news/news_post_caption.dart';
import 'news/news_view_comments.dart';

/// A news entry in the feed, as a social network post: who published it, the
/// picture from side to side, the actions and the text.
class NewsCard extends StatelessWidget {
  final News news;
  final VoidCallback onTap;
  final VoidCallback onComment;

  /// As on the home: the picture inside the margins with rounded corners, and
  /// no line to the comments.
  final bool framed;

  const NewsCard({
    super.key,
    required this.news,
    required this.onTap,
    required this.onComment,
    this.framed = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final image = news.imageUrl;
    final hasImage = image != null && image.isNotEmpty;

    Widget tappable(EdgeInsets padding, Widget child) => InkWell(
      onTap: onTap,
      child: Container(width: double.infinity, padding: padding, child: child),
    );

    return Material(
      color: cs.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          tappable(const EdgeInsets.fromLTRB(16, 12, 16, 12), NewsAuthorRow(news: news)),
          if (hasImage)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: framed ? 16 : 0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(framed ? LuminaFaithDesignSystem.radiusLg : 0),
                child: NewsPhoto(news: news, url: image, onTap: onTap),
              ),
            )
          else
            tappable(const EdgeInsets.fromLTRB(16, 2, 16, 8), NewsPostCaption(news: news, large: true)),
          NewsEngagementBar(news: news, onComment: onComment),
          if (hasImage) tappable(const EdgeInsets.fromLTRB(16, 4, 16, 0), NewsPostCaption(news: news)),
          // On the home, the comments icon is enough.
          if (framed) const SizedBox(height: 12) else NewsViewComments(news: news, onPressed: onComment),
          const Divider(height: 1),
        ],
      ),
    );
  }
}
