import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/news_comment.dart';
import '../../providers/news_comments_provider.dart';
import '../course_discussion/discussion_labels.dart';
import 'news_comment_delete_dialog.dart';

/// Time, like, reply and, for one's own comments, delete.
class NewsCommentActions extends StatelessWidget {
  final NewsComment comment;
  final VoidCallback onChanged;

  const NewsCommentActions({super.key, required this.comment, required this.onChanged});

  Future<bool> _run(BuildContext context, Future<String?> action) async {
    final messenger = ScaffoldMessenger.of(context);
    final error = await action;
    if (error != null) messenger.showSnackBar(SnackBar(content: Text(error)));
    return error == null;
  }

  Future<void> _delete(BuildContext context, NewsCommentsProvider p) async {
    if (!await confirmNewsCommentDeletion(context) || !context.mounted) return;
    if (await _run(context, p.remove(comment))) onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<NewsCommentsProvider>();
    final cs = Theme.of(context).colorScheme;
    final likes = comment.likesCount;

    Widget action(String label, VoidCallback onPressed, {bool active = false}) => TextButton(
      onPressed: p.sending ? null : onPressed,
      style: TextButton.styleFrom(
        foregroundColor: active ? cs.primary : cs.onSurfaceVariant,
        minimumSize: const Size(44, 44),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        textStyle: LuminaFaithDesignSystem.interText(13, weight: FontWeight.w600),
      ),
      child: Text(label),
    );

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Text(
            DiscussionLabels.timeAgo(context, comment.createdAt),
            style: LuminaFaithDesignSystem.interText(13, color: cs.onSurfaceVariant),
          ),
        ),
        action(
          likes > 0 ? '${context.tr('Me gusta')} · $likes' : context.tr('Me gusta'),
          () => _run(context, p.toggleLike(comment)),
          active: comment.isLiked,
        ),
        if (p.enabled) action(context.tr('Responder'), () => p.setReplyTo(comment)),
        if (comment.isMine) action(context.tr('Eliminar'), () => _delete(context, p)),
      ],
    );
  }
}
