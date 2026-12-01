import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/lesson_comment.dart';

/// Initials in a circle; tutors and staff get the active (green) tint.
class CommentAvatar extends StatelessWidget {
  final LessonCommentAuthor author;
  final double size;

  const CommentAvatar({super.key, required this.author, this.size = 36});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final highlight = author.isTutor || author.isStaff;
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: highlight ? cs.primaryContainer : cs.surfaceContainerHigh,
      foregroundColor: highlight ? cs.primary : cs.onSurface,
      child: Text(
        author.initials.isEmpty ? '?' : author.initials,
        style: TextStyle(fontSize: size * 0.36, fontWeight: FontWeight.w700),
      ),
    );
  }
}
