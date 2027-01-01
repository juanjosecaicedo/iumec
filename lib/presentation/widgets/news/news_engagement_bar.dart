import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/di/injection.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/news.dart';
import '../../../domain/entities/news_engagement.dart';
import '../../providers/news_engagement_provider.dart';
import 'news_action_button.dart';
import 'news_labels.dart';
import 'news_share.dart';

/// What the member can do with a news entry, right under it, and who liked it.
class NewsEngagementBar extends StatelessWidget {
  final News news;
  final VoidCallback onComment;

  const NewsEngagementBar({
    super.key,
    required this.news,
    required this.onComment,
  });

  Future<void> _run(
    BuildContext context,
    Future<String?> action, {
    String? done,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    final message = await action ?? done;
    if (message != null)
      messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final provider = sl<NewsEngagementProvider>();

    return ListenableBuilder(
      listenable: provider,
      builder: (context, _) {
        final e = provider.of(news);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              child: _actions(context, provider, e),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                NewsLabels.likes(context, e),
                style: e.likesCount == 0
                    ? LuminaFaithDesignSystem.interText(
                        12,
                        color: cs.onSurfaceVariant,
                      )
                    : LuminaFaithDesignSystem.interText(
                        12,
                        weight: FontWeight.w600,
                      ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _actions(
    BuildContext context,
    NewsEngagementProvider provider,
    NewsEngagement e,
  ) => Row(
    children: [
      Expanded(
        child: Wrap(
          children: [
            NewsActionButton(
              icon: e.isLiked
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              count: e.likesCount,
              tooltip: context.tr('Me gusta'),
              active: e.isLiked,
              onPressed: () => _run(context, provider.toggleLike(news)),
            ),
            NewsActionButton(
              icon: LucideIcons.messageCircle,
              count: e.commentsCount,
              tooltip: context.tr('Comentar'),
              onPressed: onComment,
            ),
            Builder(
              builder: (context) => NewsActionButton(
                icon: LucideIcons.share,
                tooltip: context.tr('Compartir'),
                onPressed: () => shareNews(context, news, provider),
              ),
            ),
          ],
        ),
      ),
      NewsActionButton(
        icon: e.isSaved
            ? Icons.bookmark_rounded
            : Icons.bookmark_border_rounded,
        tooltip: context.tr(e.isSaved ? 'Quitar de guardadas' : 'Guardar'),
        active: e.isSaved,
        onPressed: () => _run(
          context,
          provider.toggleSave(news),
          done: context.tr(e.isSaved ? 'Quitada de guardadas' : 'Guardada'),
        ),
      ),
    ],
  );
}
