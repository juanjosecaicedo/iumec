import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/news_comment.dart';
import '../member_avatar/member_avatar_view.dart';
import 'news_comment_actions.dart';

/// Avatar, who wrote it, the text and its actions.
class NewsCommentTile extends StatelessWidget {
  final NewsComment comment;
  final VoidCallback onChanged;

  const NewsCommentTile({super.key, required this.comment, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final author = comment.author;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MemberAvatarView(
            name: author.name,
            initials: author.initials.isEmpty ? null : author.initials,
            url: author.avatarUrl,
            size: 34,
            background: author.isStaff ? cs.primaryContainer : cs.surfaceContainerHigh,
            foreground: author.isStaff ? cs.primary : cs.onSurface,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainer,
                    borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text.rich(
                        TextSpan(
                          text: comment.isMine ? context.tr('Tú') : author.name,
                          children: [
                            if (author.isStaff)
                              TextSpan(text: ' · ${context.tr('Equipo')}', style: TextStyle(color: cs.primary)),
                          ],
                        ),
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 2),
                      Text(comment.body, style: const TextStyle(fontSize: 15, height: 1.4)),
                    ],
                  ),
                ),
                NewsCommentActions(comment: comment, onChanged: onChanged),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
