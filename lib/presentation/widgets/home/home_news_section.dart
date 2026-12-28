import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/di/injection.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/news.dart';
import '../../../domain/entities/news_live_event.dart';
import '../../providers/member_session_provider.dart';
import '../../providers/news_engagement_provider.dart';
import '../../providers/news_provider.dart';
import '../news/news_navigation.dart';
import '../news_card.dart';
import 'home_news_live.dart';
import 'home_section_header.dart';

/// The latest news, live, as in their own feed.
class HomeNewsSection extends StatefulWidget {
  static const maxPosts = 3;
  const HomeNewsSection({super.key});

  @override
  State<HomeNewsSection> createState() => _HomeNewsSectionState();
}

class _HomeNewsSectionState extends State<HomeNewsSection> {
  /// The feed shares its list: while it is filtered or loading, the home keeps
  /// the last news it had.
  List<News> _latest = const [];

  void _onLive(NewsLiveEvent event) {
    if (event.change == NewsLiveChange.removed) {
      setState(() => _latest = _latest.where((n) => n.id != event.newsId).toList());
      context.read<NewsProvider>().remove(event.newsId);
      return;
    }
    final memberId = sl<MemberSessionProvider>().profile?.id;
    for (final news in _latest.where((n) => n.id == event.newsId)) {
      sl<NewsEngagementProvider>().applyLive(news, event, memberId: memberId);
    }
  }

  Future<void> _refreshLive() async {
    final news = context.read<NewsProvider>();
    final member = sl<MemberSessionProvider>().profile;
    if (await news.refreshLive(memberId: member?.id, documentNumber: member?.documentNumber)) {
      sl<NewsEngagementProvider>().syncAll(news.items);
    }
  }

  @override
  Widget build(BuildContext context) {
    final news = context.watch<NewsProvider>();
    if (!news.loading && news.error == null && !news.isFiltered) {
      _latest = news.items.take(HomeNewsSection.maxPosts).toList();
    }
    // Only members have the WebSocket: a visitor's phone does not open one.
    final isMember = context.select<MemberSessionProvider, bool>((p) => p.profile != null);
    final live = isMember ? HomeNewsLive(onEvent: _onLive, onRefresh: _refreshLive) : const SizedBox.shrink();
    if (_latest.isEmpty) return live;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          live,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: HomeSectionHeader(
              title: context.tr('Noticias'),
              actionLabel: context.tr('Ver todas'),
              onAction: () => openNewsList(context),
            ),
          ),
          for (final item in _latest)
            NewsCard(
              key: ValueKey(item.id),
              news: item,
              framed: true,
              onTap: () => openNews(context, item),
              onComment: () => openNewsComments(context, item),
            ),
        ],
      ),
    );
  }
}
