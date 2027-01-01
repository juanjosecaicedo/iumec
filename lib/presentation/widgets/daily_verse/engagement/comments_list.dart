import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_verse_engagement.dart';
import '../../../providers/daily_verse_comments_provider.dart';
import '../../../providers/daily_verse_engagement_provider.dart';
import 'comment_tile.dart';

class CommentsList extends StatelessWidget {
  const CommentsList({super.key});

  Future<void> _confirmDelete(BuildContext context, DailyVerseComment comment) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.tr('Eliminar comentario')),
        content: Text(ctx.tr('Tu comentario dejará de mostrarse en el versículo.')),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(ctx.tr('Cancelar'))),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: Text(ctx.tr('Eliminar'))),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final engagement = context.read<DailyVerseEngagementProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final error = await context.read<DailyVerseCommentsProvider>().delete(comment);
    if (error != null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
    } else {
      unawaited(engagement.refresh());
    }
  }

  @override
  Widget build(BuildContext context) {
    final comments = context.watch<DailyVerseCommentsProvider>();
    final cs = Theme.of(context).colorScheme;
    final items = comments.items;

    if (comments.loading && items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            comments.error ?? context.tr('Sé el primero en comentar.'),
            textAlign: TextAlign.center,
            style: TextStyle(color: cs.onSurfaceVariant),
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: items.length + (comments.hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= items.length) {
          if (!comments.loading) {
            WidgetsBinding.instance.addPostFrameCallback((_) => comments.loadMore());
          }
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
          );
        }
        final comment = items[index];
        return CommentTile(
          comment: comment,
          onDelete: comment.isMine ? () => _confirmDelete(context, comment) : null,
        );
      },
    );
  }
}
