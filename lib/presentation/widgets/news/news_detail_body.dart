import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/cache/news_image_cache.dart';
import '../../../design_system.dart';
import '../../../domain/entities/news.dart';
import '../../providers/news_comments_provider.dart';
import '../daily_challenge/adaptive/challenge_breakpoints.dart';
import '../worship/chat/worship_chat_image_viewer.dart';
import 'news_author_row.dart';
import 'news_comments_section.dart';
import 'news_engagement_bar.dart';
import 'news_feed.dart';
import 'news_html.dart';
import 'news_photo.dart';

/// The entry as a post (picture, actions, text) and its comments in one scroll.
class NewsDetailBody extends StatefulWidget {
  final News news;
  final bool openComments;
  final Future<void> Function() onRefresh;

  /// A comment was deleted: the totals changed.
  final VoidCallback onChanged;

  const NewsDetailBody({
    super.key,
    required this.news,
    required this.openComments,
    required this.onRefresh,
    required this.onChanged,
  });

  @override
  State<NewsDetailBody> createState() => _NewsDetailBodyState();
}

class _NewsDetailBodyState extends State<NewsDetailBody> {
  final _commentsKey = GlobalKey();
  late bool _scrollPending = widget.openComments;

  void _showComments() {
    final target = _commentsKey.currentContext;
    if (target != null) Scrollable.ensureVisible(target, duration: const Duration(milliseconds: 250));
  }

  @override
  Widget build(BuildContext context) {
    final news = widget.news;
    final image = news.imageUrl;
    final hasImage = image != null && image.isNotEmpty;
    final bar = NewsEngagementBar(news: news, onComment: _showComments);
    if (_scrollPending && context.select<NewsCommentsProvider, bool>((p) => p.loaded)) {
      _scrollPending = false;
      WidgetsBinding.instance.addPostFrameCallback((_) => _showComments());
    }

    return RefreshIndicator(
      onRefresh: widget.onRefresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ChallengeReadable(
          maxWidth: NewsFeed.postWidth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: NewsAuthorRow(news: news),
              ),
              if (hasImage) ...[
                NewsPhoto(news: news, url: image, onTap: () => openWorshipChatImage(
                    context,
                    image,
                    news.title,
                    picture: NewsImageCache.provider(image),
                  )),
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
              const SizedBox(height: 16),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 4, 28),
                child: NewsCommentsSection(key: _commentsKey, onChanged: widget.onChanged),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
