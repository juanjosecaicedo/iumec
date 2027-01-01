import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../domain/entities/lesson_comment.dart';
import '../../providers/member_session_provider.dart';
import '../member_avatar/member_avatar_view.dart';

/// Initials in a circle; tutors and staff get the active (green) tint.
class CommentAvatar extends StatelessWidget {
  final LessonCommentAuthor author;
  final double size;

  const CommentAvatar({super.key, required this.author, this.size = 36});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final highlight = author.isTutor || author.isStaff;
    final member = context.select<MemberSessionProvider, ({int? id, String? url, String? color})>(
      (provider) => (
        id: provider.profile?.id,
        url: provider.profile?.avatarUrl,
        color: provider.profile?.avatarColor,
      ),
    );
    final isCurrentMember = author.memberId != null && author.memberId == member.id;
    return MemberAvatarView(
      name: author.name,
      initials: author.initials.isEmpty ? '?' : author.initials,
      url: author.avatarUrl ?? (isCurrentMember ? member.url : null),
      color: author.avatarColor ?? (isCurrentMember ? member.color : null),
      size: size,
      background: highlight ? cs.primaryContainer : cs.surfaceContainerHigh,
      foreground: highlight ? cs.primary : cs.onSurface,
      ringColor: highlight ? cs.primary : null,
    );
  }
}
