import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/di/injection.dart';
import '../../../domain/entities/news.dart';
import '../../../domain/entities/news_live_event.dart';
import '../../providers/member_session_provider.dart';
import '../../providers/news_engagement_provider.dart';
import '../../providers/news_provider.dart';
import '../../widgets/daily_challenge/adaptive/challenge_breakpoints.dart';
import '../../widgets/news/news_comments_sheet.dart';
import '../../widgets/news/news_feed.dart';
import '../../widgets/news/news_filter_chips.dart';
import '../../widgets/news/news_list_app_bar.dart';
import '../../widgets/news/news_live_mixin.dart';
import 'news_detail_screen.dart';

class NewsListView extends StatefulWidget {
  const NewsListView({super.key});

  @override
  State<NewsListView> createState() => _NewsListViewState();
}

class _NewsListViewState extends State<NewsListView> with NewsLiveMixin {
  NewsProvider get _news => context.read<NewsProvider>();
  int? get _memberId => context.read<MemberSessionProvider>().profile?.id;
  String? get _document => context.read<MemberSessionProvider>().profile?.documentNumber;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _refresh();
    });
  }

  Future<void> _refresh() async {
    await _news.refresh(memberId: _memberId, documentNumber: _document);
    // The new feed brings its own totals.
    sl<NewsEngagementProvider>().reset();
  }

  @override
  void onNewsLive(NewsLiveEvent event) {
    switch (event.change) {
      case NewsLiveChange.engagement || NewsLiveChange.comments:
        for (final news in _news.items.where((n) => n.id == event.newsId)) {
          sl<NewsEngagementProvider>().applyLive(news, event, memberId: _memberId);
        }
      case NewsLiveChange.removed:
        _news.remove(event.newsId);
      case NewsLiveChange.entry || NewsLiveChange.connected:
        settle(_refreshLive);
    }
  }

  Future<void> _refreshLive() async {
    final news = _news;
    if (await news.refreshLive(memberId: _memberId, documentNumber: _document)) {
      sl<NewsEngagementProvider>().syncAll(news.items);
    }
  }

  void _loadMore() => _news.loadMore(memberId: _memberId, documentNumber: _document);

  void _search(String text) =>
      _news.setSearchQuery(text.trim(), memberId: _memberId, documentNumber: _document);

  void _filter(String key) {
    sl<NewsEngagementProvider>().reset();
    _news.setCategory(key, memberId: _memberId, documentNumber: _document);
  }

  void _open(News news) => Navigator.of(context).push<void>(
    MaterialPageRoute(builder: (_) => NewsDetailScreen.page(newsId: news.id, initialNews: news)),
  );

  /// On a large screen the detail already has the comments beside the news.
  void _comment(News news) =>
      ChallengeBreakpoints.isWide(MediaQuery.sizeOf(context).width) ? _open(news) : showNewsComments(context, news);

  @override
  Widget build(BuildContext context) {
    final selected = context.select<NewsProvider, String>((p) => p.selectedCategory);
    return Scaffold(
      appBar: NewsListAppBar(
        memberName: context.watch<MemberSessionProvider>().profile?.fullName,
        onSearch: _search,
      ),
      body: Column(
        children: [
          NewsFilterChips(selected: selected, onSelected: _filter),
          Expanded(
            child: NewsFeed(onRefresh: _refresh, onLoadMore: _loadMore, onOpen: _open, onComment: _comment),
          ),
        ],
      ),
    );
  }
}
