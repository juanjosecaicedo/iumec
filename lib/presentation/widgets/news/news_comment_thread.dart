import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/news_comment.dart';
import '../../providers/news_comments_provider.dart';
import 'news_comment_tile.dart';

/// A comment and, folded under it, its replies.
class NewsCommentThread extends StatelessWidget {
  /// Where the text of a comment starts: its replies line up with it.
  static const indent = 48.0;

  final NewsComment comment;
  final VoidCallback onChanged;

  const NewsCommentThread({super.key, required this.comment, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<NewsCommentsProvider>();
    final cs = Theme.of(context).colorScheme;
    final replies = comment.replies;
    final open = p.isOpen(comment);
    final label = switch (replies.length) {
      _ when open => context.tr('Ocultar respuestas'),
      1 => context.tr('Ver 1 respuesta'),
      final n => context.tr('Ver {n} respuestas').replaceAll('{n}', '$n'),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        NewsCommentTile(comment: comment, onChanged: onChanged),
        if (open)
          for (final reply in replies)
            Padding(
              padding: const EdgeInsets.only(left: indent),
              child: NewsCommentTile(key: ValueKey(reply.id), comment: reply, isReply: true, onChanged: onChanged),
            ),
        if (replies.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(left: indent),
            child: Semantics(
              expanded: open,
              child: TextButton(
                onPressed: () => p.toggleReplies(comment),
                style: TextButton.styleFrom(
                  foregroundColor: cs.onSurfaceVariant,
                  minimumSize: const Size(44, 44),
                  padding: const EdgeInsets.only(right: 12),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  textStyle: LuminaFaithDesignSystem.interText(13, weight: FontWeight.w600),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(width: 28, height: 1, color: cs.outline),
                    const SizedBox(width: 12),
                    Flexible(child: Text(label)),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
