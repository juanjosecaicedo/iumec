import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/news_comment.dart';
import '../course_discussion/discussion_labels.dart';
import '../member_avatar/member_avatar_view.dart';
import 'news_comment_actions.dart';
import 'news_comment_like.dart';
import 'news_emoji_text.dart';

/// Avatar, who wrote it and when, the text, its actions and a small heart.
class NewsCommentTile extends StatelessWidget {
  final NewsComment comment;
  final bool isReply;
  final VoidCallback onChanged;

  const NewsCommentTile({super.key, required this.comment, this.isReply = false, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final author = comment.author;
    final muted = LuminaFaithDesignSystem.interText(13, color: cs.onSurfaceVariant);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: MemberAvatarView(
            name: author.name,
            initials: author.initials.isEmpty ? null : author.initials,
            url: author.avatarUrl,
            size: isReply ? 28 : 36,
            background: author.isStaff ? cs.primaryContainer : cs.surfaceContainer,
            foreground: author.isStaff ? cs.primary : cs.onSurface,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 6),
              Text.rich(
                TextSpan(
                  text: comment.isMine ? context.tr('Tú') : author.name,
                  children: [
                    if (author.isStaff)
                      TextSpan(text: ' ·\u00A0${context.tr('Equipo')}', style: TextStyle(color: cs.primary)),
                    // Unbroken, so "45 min" never ends in two lines.
                    TextSpan(
                      text: '  ${DiscussionLabels.timeAgo(context, comment.createdAt).replaceAll(' ', '\u00A0')}',
                      style: muted,
                    ),
                  ],
                ),
                style: LuminaFaithDesignSystem.interText(13, weight: FontWeight.w600),
              ),
              Text.rich(
                TextSpan(children: emojiSpans(comment.body)),
                style: LuminaFaithDesignSystem.interText(15, height: 1.4),
              ),
              NewsCommentActions(comment: comment, onChanged: onChanged),
            ],
          ),
        ),
        NewsCommentLike(comment: comment),
      ],
    );
  }
}
