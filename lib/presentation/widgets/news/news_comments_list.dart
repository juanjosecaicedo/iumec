import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../providers/news_comments_provider.dart';
import 'news_comment_thread.dart';

class NewsCommentsList extends StatelessWidget {
  final ScrollController controller;

  /// A comment was deleted: the totals changed.
  final VoidCallback onChanged;

  const NewsCommentsList({super.key, required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<NewsCommentsProvider>();
    final muted = LuminaFaithDesignSystem.interText(15, color: Theme.of(context).colorScheme.onSurfaceVariant);
    final error = p.error;

    if (p.items.isEmpty) {
      return CustomScrollView(
        controller: controller,
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (error != null) ...[
                    Text(error, textAlign: TextAlign.center, style: muted),
                    TextButton(onPressed: p.refresh, child: Text(context.tr('Reintentar'))),
                  ] else if (!p.loaded)
                    const CircularProgressIndicator()
                  else if (!p.enabled)
                    Text(
                      context.tr('Los comentarios están cerrados en esta noticia.'),
                      textAlign: TextAlign.center,
                      style: muted,
                    )
                  else ...[
                    Text(
                      context.tr('Aún no hay comentarios'),
                      textAlign: TextAlign.center,
                      style: LuminaFaithDesignSystem.titleText(20),
                    ),
                    const SizedBox(height: 4),
                    Text(context.tr('Escribe el primero.'), textAlign: TextAlign.center, style: muted),
                  ],
                ],
              ),
            ),
          ),
        ],
      );
    }

    return ListView.builder(
      controller: controller,
      padding: const EdgeInsets.fromLTRB(16, 6, 4, 16),
      itemCount: p.items.length + 1,
      itemBuilder: (context, index) {
        if (index < p.items.length) {
          final comment = p.items[index];
          return NewsCommentThread(key: ValueKey(comment.id), comment: comment, onChanged: onChanged);
        }
        if (error != null) return Text(error, style: muted);
        if (!p.hasMore) return const SizedBox.shrink();
        return TextButton(
          onPressed: p.loading ? null : p.loadMore,
          child: Text(context.tr('Ver más comentarios')),
        );
      },
    );
  }
}
