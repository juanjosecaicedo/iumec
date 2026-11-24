import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/my_daily_verse.dart';
import '../../widgets/my_daily_verses/detail_section_card.dart';
import '../../widgets/my_daily_verses/my_daily_verse_stat_tile.dart';
import '../../widgets/my_daily_verses/reactions_breakdown_card.dart';
import '../../widgets/my_daily_verses/story_funnel_card.dart';
import '../../widgets/my_daily_verses/verse_preview_card.dart';
import '../../widgets/daily_verse/summary/summary_html_view.dart';
import 'my_daily_verse_comments_launcher.dart';

/// Statistics of one of the member's publications.
class MyDailyVerseDetailScreen extends StatelessWidget {
  final MyDailyVerse item;

  const MyDailyVerseDetailScreen({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final stats = item.stats;
    final verse = item.verse;
    final title = verse.formattedReference.isNotEmpty ? verse.formattedReference : context.tr('Mi versículo');

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          VersePreviewCard(item: item),
          const SizedBox(height: 14),
          if (stats == null)
            Text(
              '${item.statusLabel}. ${context.tr('Las estadísticas aparecen al publicarse.')}',
              style: TextStyle(color: cs.onSurfaceVariant),
            )
          else ...[
            Row(children: [
              Expanded(child: SizedBox(height: 72, child: MyDailyVerseStatTile(value: stats.uniqueViewers, label: context.tr('Personas')))),
              const SizedBox(width: 8),
              Expanded(child: SizedBox(height: 72, child: MyDailyVerseStatTile(value: stats.reactionsTotal, label: context.tr('Reacciones')))),
              const SizedBox(width: 8),
              Expanded(child: SizedBox(height: 72, child: MyDailyVerseStatTile(value: stats.commentsCount, label: context.tr('Comentarios')))),
            ]),
            const SizedBox(height: 14),
            StoryFunnelCard(item: item),
            const SizedBox(height: 14),
            ReactionsBreakdownCard(
              stats: stats,
              onOpenComments: () => openMyDailyVerseComments(context, verse.id),
            ),
          ],
          if (item.hasSummary) ...[
            const SizedBox(height: 14),
            DetailSectionCard(
              title: context.tr('Tu reflexión'),
              children: [
                const SizedBox(height: 10),
                SummaryHtmlView(html: verse.summaryHtml ?? '', color: cs.onSurface, fontSize: 15),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

