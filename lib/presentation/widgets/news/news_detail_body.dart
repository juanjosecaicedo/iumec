import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../design_system.dart';
import '../../../domain/entities/news.dart';
import '../../providers/news_comments_provider.dart';
import '../daily_challenge/adaptive/challenge_breakpoints.dart';
import 'news_author_row.dart';
import 'news_comments_section.dart';
import 'news_engagement_bar.dart';
import 'news_html.dart';
import 'news_image.dart';

/// The entry, its actions and its comments in one scroll.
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
    if (_scrollPending && context.select<NewsCommentsProvider, bool>((p) => p.loaded)) {
      _scrollPending = false;
      WidgetsBinding.instance.addPostFrameCallback((_) => _showComments());
    }

    return RefreshIndicator(
      onRefresh: widget.onRefresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ChallengeReadable(
          maxWidth: 640,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    NewsAuthorRow(news: news),
                    const SizedBox(height: 16),
                    Text(
                      news.title,
                      style: LuminaFaithDesignSystem.titleText(24, height: 1.28),
                    ),
                  ],
                ),
              ),
              if (image != null && image.isNotEmpty) NewsImage(url: image, whole: true),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    NewsHtml(html: news.content),
                    const SizedBox(height: 16),
                    NewsEngagementBar(news: news, onComment: _showComments),
                    const SizedBox(height: 4),
                    const Divider(height: 1),
                    const SizedBox(height: 18),
                    NewsCommentsSection(key: _commentsKey, onChanged: widget.onChanged),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
