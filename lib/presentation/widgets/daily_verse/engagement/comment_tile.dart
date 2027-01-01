import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/utils/daily_verse_formatters.dart';
import '../../../../domain/entities/daily_verse_engagement.dart';
import '../../../providers/member_session_provider.dart';
import '../../member_avatar/member_avatar_view.dart';

class CommentTile extends StatelessWidget {
  final DailyVerseComment comment;
  final VoidCallback? onDelete;

  const CommentTile({super.key, required this.comment, this.onDelete});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final name = comment.isMine ? context.tr('Tú') : comment.authorName;
    final when = dailyVerseRelativeTime(comment.createdAt, justNow: context.tr('ahora'));
    final currentMember = context.select<MemberSessionProvider, ({String? url, String? color})>(
      (provider) => (url: provider.profile?.avatarUrl, color: provider.profile?.avatarColor),
    );
    final avatarUrl = comment.isAnonymous ? null : comment.avatarUrl ?? (comment.isMine ? currentMember.url : null);
    final avatarColor = comment.isAnonymous
        ? null
        : comment.avatarColor ?? (comment.isMine ? currentMember.color : null);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MemberAvatarView(
            name: comment.authorName,
            initials: dailyVerseInitials(comment.authorName),
            url: avatarUrl,
            color: avatarColor,
            size: 34,
            background: cs.surfaceContainer,
            foreground: cs.onSurface,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                    if (comment.isAnonymous) _anonymousBadge(context, cs),
                    Text(when, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                  ],
                ),
                const SizedBox(height: 2),
                Text(comment.body, style: const TextStyle(fontSize: 14, height: 1.4)),
                if (onDelete != null)
                  TextButton(
                    onPressed: onDelete,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(0, 32),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      foregroundColor: cs.onSurfaceVariant,
                    ),
                    child: Text(context.tr('Eliminar'), style: const TextStyle(fontSize: 12)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _anonymousBadge(BuildContext context, ColorScheme cs) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        border: Border.all(color: cs.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(context.tr('Anónimo'), style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
    );
  }
}
