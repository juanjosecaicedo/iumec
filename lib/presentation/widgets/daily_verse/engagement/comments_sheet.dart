import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/daily_verse_comments_provider.dart';
import '../../../providers/daily_verse_engagement_provider.dart';
import 'comments_list.dart';
import 'comments_sheet_footer.dart';
import 'reaction_chips.dart';

/// Opens the comments of the current story in a bottom sheet.
Future<void> showDailyVerseComments(
  BuildContext context,
  DailyVerseEngagementProvider engagement,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: engagement),
        ChangeNotifierProvider(
          create: (_) => sl<DailyVerseCommentsProvider>()
            ..load(engagement.verseId, engagement.viewer),
        ),
      ],
      child: const DailyVerseCommentsSheet(),
    ),
  );
}

class DailyVerseCommentsSheet extends StatelessWidget {
  const DailyVerseCommentsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final count = context.select<DailyVerseEngagementProvider, int>((p) => p.summary.commentsCount);
    final height = MediaQuery.of(context).size.height * 0.75;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SizedBox(
        height: height,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 4, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${context.tr('Comentarios')} · $count',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  IconButton(
                    tooltip: context.tr('Cerrar'),
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(LucideIcons.x, size: 20),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: cs.outlineVariant),
            const ReactionChips(),
            const Expanded(child: CommentsList()),
            Divider(height: 1, color: cs.outlineVariant),
            const CommentsSheetFooter(),
          ],
        ),
      ),
    );
  }
}
