import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/my_daily_verse.dart';
import '../daily_verse/daily_verse_theme_helper.dart';

/// Neutral preview of the published verse (theme shown only as a dot).
class VersePreviewCard extends StatelessWidget {
  final MyDailyVerse item;

  const VersePreviewCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final verse = item.verse;
    final dot = DailyVerseThemeHelper.parseHexColor(verse.themeBackgroundColor, fallback: cs.onSurfaceVariant);
    final meta = [
      if (verse.verseDate != null) verse.verseDate!,
      verse.bibleVersion,
      if (item.hasSummary) context.tr('Con resumen'),
    ].join(' · ');

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '“${verse.verseText}”',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(height: 1.45, fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 12),
            Row(children: [
              Container(width: 8, height: 8, decoration: BoxDecoration(color: dot, shape: BoxShape.circle)),
              const SizedBox(width: 8),
              Expanded(child: Text(meta, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant))),
            ]),
          ],
        ),
      ),
    );
  }
}
