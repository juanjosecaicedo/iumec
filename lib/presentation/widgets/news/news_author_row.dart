import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/news.dart';
import '../course_discussion/discussion_labels.dart';
import '../member_avatar/member_avatar_view.dart';
import 'news_labels.dart';

/// Who published it, the kind of news and when.
class NewsAuthorRow extends StatelessWidget {
  final News news;
  const NewsAuthorRow({super.key, required this.news});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final name = news.authorName ?? news.churchName ?? context.tr('Equipo de la iglesia');
    final details = [
      NewsLabels.category(context, news.category),
      if (news.authorName != null) news.churchName,
      DiscussionLabels.timeAgo(context, news.publishedAt ?? news.createdAt),
    ].whereType<String>().where((text) => text.isNotEmpty).join(' · ');

    return Row(
      children: [
        MemberAvatarView(
          name: name,
          url: news.authorAvatarUrl,
          size: 42,
          background: cs.surfaceContainerHigh,
          foreground: cs.onSurface,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
              Text(
                details,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
