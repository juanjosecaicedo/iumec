import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/news.dart';
import '../daily_challenge/adaptive/challenge_breakpoints.dart';
import 'news_comments_sheet.dart';
import 'news_detail_post.dart';
import 'news_detail_split.dart';
import 'news_feed.dart';
import 'news_view_comments.dart';

/// The entry as a post. On a phone its comments open in a sheet; on a large
/// screen they are always beside it.
class NewsDetailBody extends StatefulWidget {
  final News news;
  final bool openComments;
  final Future<void> Function() onRefresh;

  const NewsDetailBody({
    super.key,
    required this.news,
    required this.openComments,
    required this.onRefresh,
  });

  @override
  State<NewsDetailBody> createState() => _NewsDetailBodyState();
}

class _NewsDetailBodyState extends State<NewsDetailBody> {
  bool get _isWide =>
      ChallengeBreakpoints.isWide(MediaQuery.sizeOf(context).width);

  @override
  void initState() {
    super.initState();
    if (!widget.openComments) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_isWide) _showComments();
    });
  }

  void _showComments() => showNewsComments(context, widget.news);

  @override
  Widget build(BuildContext context) {
    final news = widget.news;
    if (_isWide)
      return NewsDetailSplit(news: news, onRefresh: widget.onRefresh);
    return RefreshIndicator(
      onRefresh: widget.onRefresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: SafeArea(
          top: false,
          minimum: const EdgeInsets.only(bottom: 24),
          child: ChallengeReadable(
            maxWidth: NewsFeed.postWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                NewsDetailPost(news: news, onComment: _showComments),
                NewsViewComments(news: news, onPressed: _showComments),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
