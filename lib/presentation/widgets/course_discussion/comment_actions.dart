import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/lesson_comment.dart';
import '../../providers/lesson_discussion_provider.dart';
import 'comment_edit_dialog.dart';

enum CommentAction { edit, delete, resolve, reopen, accept }

/// Actions the member may take on [comment] ([root] is its thread).
List<CommentAction> commentActionsFor(LessonComment comment, LessonComment root) => [
      if (comment.isRoot && comment.canResolve) comment.isResolved ? CommentAction.reopen : CommentAction.resolve,
      if (!comment.isRoot && root.canResolve && root.acceptedReplyId != comment.id) CommentAction.accept,
      if (comment.canEdit) CommentAction.edit,
      if (comment.canDelete) CommentAction.delete,
    ];

String commentActionLabel(BuildContext context, CommentAction action) => switch (action) {
      CommentAction.edit => context.tr('Editar'),
      CommentAction.delete => context.tr('Eliminar'),
      CommentAction.resolve => context.tr('Marcar como resuelta'),
      CommentAction.reopen => context.tr('Reabrir pregunta'),
      CommentAction.accept => context.tr('Esta respuesta resolvió la duda'),
    };

Future<void> runCommentAction(BuildContext context, CommentAction action, LessonComment comment, LessonComment root) async {
  final p = context.read<LessonDiscussionProvider>();
  final messenger = ScaffoldMessenger.of(context);
  String? error;
  switch (action) {
    case CommentAction.edit:
      final body = await showCommentEditDialog(context, comment.body);
      if (body == null) return;
      error = await p.edit(comment, body);
    case CommentAction.delete:
      if (!await _confirmDelete(context)) return;
      error = await p.remove(comment);
    case CommentAction.resolve:
      error = await p.resolve(comment, resolved: true);
    case CommentAction.reopen:
      error = await p.resolve(comment, resolved: false);
    case CommentAction.accept:
      error = await p.resolve(root, resolved: true, acceptedReplyId: comment.id);
  }
  if (error != null) messenger.showSnackBar(SnackBar(content: Text(error)));
}

Future<bool> _confirmDelete(BuildContext context) async =>
    await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.tr('¿Eliminar comentario?')),
        content: Text(context.tr('Se eliminará junto con sus respuestas.')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(context.tr('Cancelar'))),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: Theme.of(dialogContext).colorScheme.error),
            child: Text(context.tr('Eliminar')),
          ),
        ],
      ),
    ) ??
    false;
