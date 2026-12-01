import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/lesson_discussion_provider.dart';
import '../prayer_requests/prayer_empty_error_view.dart';
import 'comment_thread.dart';

/// Threads with pull to refresh, "load more" and the empty and error states.
class DiscussionList extends StatelessWidget {
  const DiscussionList({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<LessonDiscussionProvider>();
    if (p.loading && p.items.isEmpty) return const Center(child: CircularProgressIndicator());
    if (p.error != null && p.items.isEmpty) {
      return PrayerEmptyOrErrorView(
        icon: Icons.cloud_off_outlined,
        title: context.tr('No se pudo cargar'),
        subtitle: p.error ?? '',
        actionLabel: context.tr('Reintentar'),
        onAction: p.refresh,
      );
    }
    if (p.items.isEmpty) {
      return PrayerEmptyOrErrorView(
        icon: Icons.forum_outlined,
        title: context.tr('Aún no hay publicaciones'),
        subtitle: context.tr('Haz la primera pregunta o comparte lo que aprendiste.'),
      );
    }
    return RefreshIndicator(
      onRefresh: p.refresh,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        itemCount: p.items.length + (p.hasMore ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, i) {
          if (i == p.items.length) {
            return Center(
              child: p.loading
                  ? const Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator())
                  : TextButton(onPressed: p.loadMore, child: Text(context.tr('Cargar más'))),
            );
          }
          final thread = p.items[i];
          return CommentThread(key: ValueKey(thread.id), comment: thread, onReply: p.setReplyTo);
        },
      ),
    );
  }
}
