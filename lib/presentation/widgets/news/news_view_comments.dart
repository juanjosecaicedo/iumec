import 'package:material_ui/material_ui.dart';
import '../../../core/di/injection.dart';
import '../../../design_system.dart';
import '../../../domain/entities/news.dart';
import '../../providers/news_engagement_provider.dart';
import 'news_labels.dart';

/// "Ver los 3 comentarios" under a post; nothing but air while there are none.
class NewsViewComments extends StatelessWidget {
  final News news;
  final VoidCallback onPressed;

  const NewsViewComments({
    super.key,
    required this.news,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final provider = sl<NewsEngagementProvider>();
    return ListenableBuilder(
      listenable: provider,
      builder: (context, _) {
        final count = provider.of(news).commentsCount;
        if (count == 0) return const SizedBox(height: 16);
        return Padding(
          padding: const EdgeInsets.only(left: 8, right: 8, bottom: 4),
          child: TextButton(
            onPressed: onPressed,
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.onSurfaceVariant,
              minimumSize: const Size(44, 44),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              textStyle: LuminaFaithDesignSystem.interText(14),
            ),
            child: Text(NewsLabels.viewComments(context, count)),
          ),
        );
      },
    );
  }
}
