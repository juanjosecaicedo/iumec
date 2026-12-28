import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/news_comment.dart';
import '../../providers/news_comments_provider.dart';
import 'news_comment_delete_dialog.dart';

/// Waits for [action] and shows its error, if any. Returns whether it worked.
Future<bool> runNewsCommentAction(BuildContext context, Future<String?> action) async {
  final messenger = ScaffoldMessenger.of(context);
  final error = await action;
  if (error != null) messenger.showSnackBar(SnackBar(content: Text(error)));
  return error == null;
}

/// Reply and, for one's own comments, delete.
class NewsCommentActions extends StatelessWidget {
  final NewsComment comment;
  final VoidCallback onChanged;

  const NewsCommentActions({super.key, required this.comment, required this.onChanged});

  Future<void> _delete(BuildContext context, NewsCommentsProvider p) async {
    if (!await confirmNewsCommentDeletion(context) || !context.mounted) return;
    if (await runNewsCommentAction(context, p.remove(comment))) onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<NewsCommentsProvider>();

    Widget action(String label, VoidCallback onPressed) => TextButton(
      onPressed: p.sending ? null : onPressed,
      style: TextButton.styleFrom(
        foregroundColor: Theme.of(context).colorScheme.onSurfaceVariant,
        minimumSize: const Size(44, 44),
        padding: const EdgeInsets.only(right: 18),
        alignment: Alignment.centerLeft,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        textStyle: LuminaFaithDesignSystem.interText(13, weight: FontWeight.w600),
      ),
      child: Text(label),
    );

    return Wrap(
      children: [
        if (p.enabled) action(context.tr('Responder'), () => p.setReplyTo(comment)),
        if (comment.isMine) action(context.tr('Eliminar'), () => _delete(context, p)),
        if (!p.enabled && !comment.isMine) const SizedBox(height: 14),
      ],
    );
  }
}
