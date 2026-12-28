import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/di/injection.dart';
import '../../../domain/entities/news.dart';
import '../../providers/member_session_provider.dart';
import '../../providers/news_provider.dart';
import '../../screens/news/news_detail_screen.dart';
import '../../screens/news/news_list_screen.dart';
import '../daily_challenge/adaptive/challenge_breakpoints.dart';
import 'news_comments_sheet.dart';

Future<void> openNews(BuildContext context, News news) => Navigator.of(context).push<void>(
  MaterialPageRoute(builder: (_) => NewsDetailScreen.page(newsId: news.id, initialNews: news)),
);

/// On a large screen the detail already has the comments beside the news.
Future<void> openNewsComments(BuildContext context, News news) =>
    ChallengeBreakpoints.isWide(MediaQuery.sizeOf(context).width)
    ? openNews(context, news)
    : showNewsComments(context, news);

Future<void> openNewsList(BuildContext context) => Navigator.of(context).push<void>(
  MaterialPageRoute(
    builder: (_) => MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: sl<MemberSessionProvider>()),
        ChangeNotifierProvider.value(value: sl<NewsProvider>()),
      ],
      child: const NewsListScreen(),
    ),
  ),
);
