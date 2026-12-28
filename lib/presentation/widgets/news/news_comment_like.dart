import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/news_comment.dart';
import '../../providers/news_comments_provider.dart';
import 'news_comment_actions.dart';

/// Small heart at the end of a comment, with its total below.
class NewsCommentLike extends StatelessWidget {
  final NewsComment comment;
  const NewsCommentLike({super.key, required this.comment});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<NewsCommentsProvider>();
    final cs = Theme.of(context).colorScheme;
    final color = comment.isLiked ? cs.primary : cs.onSurfaceVariant;
    return Semantics(
      button: true,
      toggled: comment.isLiked,
      label: context.tr('Me gusta'),
      child: InkResponse(
        radius: 24,
        onTap: p.sending ? null : () => runNewsCommentAction(context, p.toggleLike(comment)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(comment.isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded, size: 18, color: color),
              if (comment.likesCount > 0)
                Text('${comment.likesCount}', style: LuminaFaithDesignSystem.interText(12, color: color)),
            ],
          ),
        ),
      ),
    );
  }
}
