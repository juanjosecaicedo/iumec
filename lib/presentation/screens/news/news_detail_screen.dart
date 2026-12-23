import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/di/injection.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/news.dart';
import '../../providers/member_session_provider.dart';
import '../../providers/news_comments_provider.dart';
import '../../providers/news_detail_provider.dart';
import '../../providers/news_engagement_provider.dart';
import '../../widgets/news/news_comment_composer.dart';
import '../../widgets/news/news_detail_body.dart';
import '../../widgets/news/news_state_message.dart';

/// A news entry with its comments. Build it with [page].
class NewsDetailScreen extends StatefulWidget {
  final int newsId;
  final News? initialNews;
  final bool openComments;

  const NewsDetailScreen._({required this.newsId, this.initialNews, required this.openComments});

  /// The screen with the providers it needs.
  static Widget page({required int newsId, News? initialNews, bool openComments = false}) => MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => sl<NewsDetailProvider>()),
      ChangeNotifierProvider(create: (_) => sl<NewsCommentsProvider>()..open(newsId)),
    ],
    child: NewsDetailScreen._(newsId: newsId, initialNews: initialNews, openComments: openComments),
  );

  @override
  State<NewsDetailScreen> createState() => _NewsDetailScreenState();
}

class _NewsDetailScreenState extends State<NewsDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  Future<void> _load() async {
    final detail = context.read<NewsDetailProvider>();
    final member = sl<MemberSessionProvider>().profile;
    await detail.load(id: widget.newsId, memberId: member?.id, documentNumber: member?.documentNumber);
    final news = detail.news;
    if (news != null && detail.error == null) sl<NewsEngagementProvider>().sync(news);
  }

  Future<void> _refresh() => Future.wait([_load(), context.read<NewsCommentsProvider>().refresh()]);

  @override
  Widget build(BuildContext context) {
    final detail = context.watch<NewsDetailProvider>();
    final news = detail.news ?? widget.initialNews;
    final error = detail.error;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Noticia'))),
      body: switch (news) {
        final News item => Column(
          children: [
            Expanded(
              child: NewsDetailBody(
                news: item,
                openComments: widget.openComments,
                onRefresh: _refresh,
                onChanged: _load,
              ),
            ),
            NewsCommentComposer(onSent: _load),
          ],
        ),
        _ when error != null => NewsStateMessage(title: error, onRetry: _load),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}
