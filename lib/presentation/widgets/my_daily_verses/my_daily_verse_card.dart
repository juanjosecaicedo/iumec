import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/my_daily_verse.dart';
import 'my_daily_verse_badges.dart';
import 'verse_date_badge.dart';

/// One publication in "Mis publicaciones" with its quick stats.
class MyDailyVerseCard extends StatelessWidget {
  final MyDailyVerse item;
  final VoidCallback onTap;

  const MyDailyVerseCard({super.key, required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final stats = item.stats;
    final verse = item.verse;
    final reference = verse.formattedReference.isNotEmpty
        ? verse.formattedReference
        : '${verse.displayBook} ${verse.referenceChapter}:${verse.referenceVerses}';

    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              VerseDateBadge(verse: verse),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(reference, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                        ),
                        VerseStatusBadge(label: item.statusLabel, active: item.isPublished),
                      ],
                    ),
                    const SizedBox(height: 6),
                    if (stats == null)
                      Text(
                        context.tr('Las estadísticas aparecen al publicarse.'),
                        style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
                      )
                    else
                      Wrap(spacing: 14, runSpacing: 4, children: [
                        VerseMetric(icon: LucideIcons.eye, value: stats.uniqueViewers),
                        VerseMetric(icon: LucideIcons.heart, value: stats.reactionsTotal),
                        VerseMetric(icon: LucideIcons.messageCircle, value: stats.commentsCount),
                        if (item.hasSummary) const VerseMetric(icon: LucideIcons.layers, value: 3),
                      ]),
                  ],
                ),
              ),
              Icon(LucideIcons.chevronRight, size: 18, color: cs.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
