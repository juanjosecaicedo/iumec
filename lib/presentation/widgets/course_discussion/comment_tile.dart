import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/lesson_comment.dart';
import 'comment_actions.dart';
import 'comment_avatar.dart';
import 'comment_header.dart';

/// One post: avatar, header, text, and "Reply" plus its menu of actions.
class CommentTile extends StatelessWidget {
  final LessonComment comment;
  final LessonComment root;
  final VoidCallback onReply;

  const CommentTile({super.key, required this.comment, required this.root, required this.onReply});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final actions = commentActionsFor(comment, root);
    final isReply = !comment.isRoot;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CommentAvatar(author: comment.author, size: isReply ? 30 : 36),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CommentHeader(comment: comment, isAccepted: isReply && root.acceptedReplyId == comment.id),
              const SizedBox(height: 4),
              Text(comment.body, style: const TextStyle(fontSize: 15, height: 1.4)),
              Row(
                children: [
                  TextButton.icon(
                    onPressed: onReply,
                    style: TextButton.styleFrom(
                      foregroundColor: cs.onSurfaceVariant,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: const Size(44, 40),
                    ),
                    icon: const Icon(Icons.reply_rounded, size: 18),
                    label: Text(context.tr('Responder')),
                  ),
                  const Spacer(),
                  if (actions.isNotEmpty)
                    PopupMenuButton<CommentAction>(
                      tooltip: context.tr('Más opciones'),
                      icon: Icon(Icons.more_horiz_rounded, color: cs.onSurfaceVariant),
                      onSelected: (a) => runCommentAction(context, a, comment, root),
                      itemBuilder: (_) => [
                        for (final a in actions)
                          PopupMenuItem(
                            value: a,
                            child: Text(
                              commentActionLabel(context, a),
                              style: a == CommentAction.delete ? TextStyle(color: cs.error) : null,
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
