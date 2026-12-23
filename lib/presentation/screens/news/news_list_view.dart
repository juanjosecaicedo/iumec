import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/di/injection.dart';
import '../../../domain/entities/news.dart';
import '../../providers/member_session_provider.dart';
import '../../providers/news_engagement_provider.dart';
import '../../providers/news_provider.dart';
import '../../widgets/news/news_feed.dart';
import '../../widgets/news/news_filter_chips.dart';
import '../../widgets/news/news_list_app_bar.dart';
import 'news_detail_screen.dart';

class NewsListView extends StatefulWidget {
  const NewsListView({super.key});

  @override
  State<NewsListView> createState() => _NewsListViewState();
}

class _NewsListViewState extends State<NewsListView> {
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

  void _loadMore() => _news.loadMore(memberId: _memberId, documentNumber: _document);

  void _search(String text) =>
      _news.setSearchQuery(text.trim(), memberId: _memberId, documentNumber: _document);

  void _filter(String key) {
    sl<NewsEngagementProvider>().reset();
    _news.setCategory(key, memberId: _memberId, documentNumber: _document);
  }

  void _open(News news, {bool openComments = false}) => Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => NewsDetailScreen.page(newsId: news.id, initialNews: news, openComments: openComments),
    ),
  );

  void _leave() {
    _news.reset();
    context.read<MemberSessionProvider>().clearSession();
  }

  @override
  Widget build(BuildContext context) {
    final selected = context.select<NewsProvider, String>((p) => p.selectedCategory);
    return Scaffold(
      appBar: NewsListAppBar(
        memberName: context.watch<MemberSessionProvider>().profile?.fullName,
        onSearch: _search,
        onLeave: _leave,
      ),
      body: Column(
        children: [
          NewsFilterChips(selected: selected, onSelected: _filter),
          Expanded(
            child: NewsFeed(onRefresh: _refresh, onLoadMore: _loadMore, onOpen: _open),
          ),
        ],
      ),
    );
  }
}
