import 'package:material_ui/material_ui.dart';
import '../../../core/di/injection.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/news.dart';
import '../../../domain/entities/news_engagement.dart';
import '../../providers/news_engagement_provider.dart';
import 'news_action_button.dart';
import 'news_labels.dart';
import 'news_share.dart';

/// Totals of a news entry and what the member can do with it.
class NewsEngagementBar extends StatelessWidget {
  final News news;
  final VoidCallback onComment;

  const NewsEngagementBar({super.key, required this.news, required this.onComment});

  Future<void> _run(BuildContext context, Future<String?> action) async {
    final messenger = ScaffoldMessenger.of(context);
    final error = await action;
    if (error != null) messenger.showSnackBar(SnackBar(content: Text(error)));
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final provider = sl<NewsEngagementProvider>();
    final muted = TextStyle(fontSize: 13, color: cs.onSurfaceVariant);

    return ListenableBuilder(
      listenable: provider,
      builder: (context, _) {
        final e = provider.of(news);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 2,
              children: [
                Text(NewsLabels.likes(context, e), style: muted),
                Text(NewsLabels.comments(context, e.commentsCount), style: muted),
              ],
            ),
            const SizedBox(height: 10),
            const Divider(height: 1),
            const SizedBox(height: 4),
            _actions(context, provider, e),
          ],
        );
      },
    );
  }

  Widget _actions(BuildContext context, NewsEngagementProvider provider, NewsEngagement e) => LayoutBuilder(
    builder: (context, box) {
      final roomy = box.maxWidth >= MediaQuery.textScalerOf(context).scale(340);
      final comment = NewsActionButton(
        icon: Icons.chat_bubble_outline_rounded,
        label: roomy ? context.tr('Comentar') : null,
        tooltip: context.tr('Comentar'),
        onPressed: onComment,
      );
      return Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: NewsActionButton(
                    icon: e.isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    label: context.tr('Me gusta'),
                    tooltip: context.tr('Me gusta'),
                    active: e.isLiked,
                    onPressed: () => _run(context, provider.toggleLike(news)),
                  ),
                ),
                if (roomy) Flexible(child: comment) else comment,
                Builder(
                  builder: (context) => NewsActionButton(
                    icon: Icons.ios_share_rounded,
                    tooltip: context.tr('Compartir'),
                    onPressed: () => shareNews(context, news, provider),
                  ),
                ),
              ],
            ),
          ),
          NewsActionButton(
            icon: e.isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
            tooltip: context.tr(e.isSaved ? 'Quitar de guardadas' : 'Guardar'),
            active: e.isSaved,
            onPressed: () => _run(context, provider.toggleSave(news)),
          ),
        ],
      );
    },
  );
}
