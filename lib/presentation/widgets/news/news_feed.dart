import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/cache/news_image_cache.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/news.dart';
import '../../providers/news_provider.dart';
import '../daily_challenge/adaptive/challenge_breakpoints.dart';
import '../news_card.dart';
import 'news_image.dart';
import 'news_state_message.dart';

/// The list of news with infinite scroll and pull to refresh.
class NewsFeed extends StatelessWidget {
  /// On large screens a post keeps the size of a phone's.
  static const postWidth = NewsImage.maxWidth;

  final Future<void> Function() onRefresh;
  final VoidCallback onLoadMore;
  final void Function(News news, {bool openComments}) onOpen;

  const NewsFeed({super.key, required this.onRefresh, required this.onLoadMore, required this.onOpen});

  bool _onScroll(ScrollNotification scroll) {
    if (scroll.metrics.axis == Axis.vertical && scroll.metrics.extentAfter < 400) onLoadMore();
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<NewsProvider>();
    if (p.loading) return const Center(child: CircularProgressIndicator());

    final error = p.error;
    if (error != null && p.items.isEmpty) return NewsStateMessage(title: error, onRetry: onRefresh);

    if (p.isEmpty) {
      final onlySaved = p.selectedCategory == NewsProvider.savedFilter;
      return NewsStateMessage(
        icon: onlySaved ? Icons.bookmark_border_rounded : Icons.newspaper_rounded,
        title: context.tr(onlySaved ? 'Aún no has guardado noticias' : 'No hay noticias disponibles'),
        detail: context.tr(
          onlySaved
              ? 'Toca el marcador de una noticia para encontrarla aquí.'
              : 'No se encontraron publicaciones en esta sección.',
        ),
        onRetry: onRefresh,
      );
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 24),
          itemCount: p.items.length + (p.hasMore ? 1 : 0),
          itemBuilder: (context, index) {
            if (index >= p.items.length) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            final news = p.items[index];
            NewsImageCache.warm(p.items.skip(index + 1).take(NewsImageCache.ahead).map((n) => n.imageUrl));
            return ChallengeReadable(
              maxWidth: postWidth,
              child: NewsCard(
                news: news,
                onTap: () => onOpen(news),
                onComment: () => onOpen(news, openComments: true),
              ),
            );
          },
        ),
      ),
    );
  }
}
