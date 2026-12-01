import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/lesson_comment.dart';
import 'comment_tile.dart';

/// A top-level post with its replies indented under a guide line. Long
/// threads show the last two replies until expanded.
class CommentThread extends StatefulWidget {
  final LessonComment comment;
  final ValueChanged<LessonComment> onReply;

  const CommentThread({super.key, required this.comment, required this.onReply});

  @override
  State<CommentThread> createState() => _CommentThreadState();
}

class _CommentThreadState extends State<CommentThread> {
  static const _collapsedCount = 2;
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final root = widget.comment;
    final replies = root.replies;
    final hidden = !_expanded && replies.length > _collapsedCount ? replies.length - _collapsedCount : 0;
    final visible = replies.skip(hidden).toList();
    final more = context.tr('Ver {n} respuestas anteriores').replaceAll('{n}', '$hidden');

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 6, 4),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CommentTile(comment: root, root: root, onReply: () => widget.onReply(root)),
          if (replies.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(left: 17, bottom: 8),
              padding: const EdgeInsets.only(left: 14),
              decoration: BoxDecoration(border: Border(left: BorderSide(color: cs.outlineVariant, width: 2))),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (hidden > 0)
                    TextButton(onPressed: () => setState(() => _expanded = true), child: Text(more)),
                  for (final reply in visible)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: CommentTile(comment: reply, root: root, onReply: () => widget.onReply(reply)),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
