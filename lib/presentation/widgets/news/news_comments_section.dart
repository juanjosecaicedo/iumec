import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../providers/news_comments_provider.dart';
import 'news_comment_tile.dart';

class NewsCommentsSection extends StatelessWidget {
  final VoidCallback onChanged;
  const NewsCommentsSection({super.key, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<NewsCommentsProvider>();
    final muted = LuminaFaithDesignSystem.interText(15, color: Theme.of(context).colorScheme.onSurfaceVariant);
    final error = p.error;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.tr('Comentarios'), style: LuminaFaithDesignSystem.titleText(18)),
        const SizedBox(height: 14),
        if (p.loading && !p.loaded) const Center(child: CircularProgressIndicator()),
        if (error != null) ...[
          Text(error, style: muted),
          TextButton(onPressed: p.refresh, child: Text(context.tr('Reintentar'))),
        ],
        if (p.loaded && p.items.isEmpty)
          Text(
            context.tr(
              p.enabled
                  ? 'Todavía no hay comentarios. Escribe el primero.'
                  : 'Los comentarios están cerrados en esta noticia.',
            ),
            style: muted,
          ),
        for (final comment in p.items) ...[
          NewsCommentTile(comment: comment, onChanged: onChanged),
          for (final reply in comment.replies)
            Padding(
              padding: const EdgeInsets.only(left: 44),
              child: NewsCommentTile(comment: reply, onChanged: onChanged),
            ),
        ],
        if (p.hasMore && p.loaded)
          TextButton(
            onPressed: p.loading ? null : p.loadMore,
            child: Text(context.tr('Ver más comentarios')),
          ),
      ],
    );
  }
}
