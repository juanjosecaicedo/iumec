import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/di/injection.dart';
import '../../../design_system.dart';
import '../../providers/member_session_provider.dart';
import '../../providers/news_provider.dart';
import '../../screens/news/news_list_screen.dart';
import 'home_featured_news_card.dart';
import 'home_featured_news_empty_card.dart';
import 'home_section_header.dart';

class HomeFeaturedNewsSection extends StatelessWidget {
  const HomeFeaturedNewsSection({super.key});

  void _openNewsList(BuildContext context) {
    Navigator.push(
      context,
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
  }

  @override
  Widget build(BuildContext context) {
    final newsProvider = context.watch<NewsProvider>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeSectionHeader(
          title: 'Noticias & Anuncios',
          onAction: () => _openNewsList(context),
        ),
        if (newsProvider.items.isNotEmpty)
          HomeFeaturedNewsCard(news: newsProvider.items.first)
        else
          HomeFeaturedNewsEmptyCard(onExplore: () => _openNewsList(context)),
        const SizedBox(height: LuminaFaithDesignSystem.spaceLg),
      ],
    );
  }
}

