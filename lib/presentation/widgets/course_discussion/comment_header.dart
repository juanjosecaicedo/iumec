import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/lesson_comment.dart';
import 'comment_badge.dart';
import 'discussion_labels.dart';

/// Author, role badge, post type and status markers, and the time.
class CommentHeader extends StatelessWidget {
  final LessonComment comment;
  final bool isAccepted;

  const CommentHeader({super.key, required this.comment, this.isAccepted = false});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final a = comment.author;
    final time = DiscussionLabels.timeAgo(context, comment.createdAt);
    return Wrap(
      spacing: 6,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(comment.isMine ? context.tr('Tú') : a.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
        if (a.isTutor) CommentBadge(label: context.tr('Tutor'), icon: Icons.school_outlined, active: true),
        if (a.isStaff) CommentBadge(label: context.tr('Equipo'), icon: Icons.verified_outlined, active: true),
        if (comment.isRoot && comment.type != LessonCommentType.comment)
          CommentBadge(label: DiscussionLabels.type(context, comment.type), icon: DiscussionLabels.typeIcon(comment.type)),
        if (comment.isPinned) CommentBadge(label: context.tr('Fijado'), icon: Icons.push_pin_outlined),
        if (comment.isRoot && comment.isQuestion && comment.isResolved)
          CommentBadge(label: context.tr('Resuelta'), icon: Icons.check_rounded, active: true),
        if (isAccepted) CommentBadge(label: context.tr('Respuesta aceptada'), icon: Icons.check_circle_outline, active: true),
        Text(
          [time, if (comment.isEdited) context.tr('editado')].where((s) => s.isNotEmpty).join(' · '),
          style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
        ),
      ],
    );
  }
}
