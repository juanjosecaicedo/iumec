import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/my_daily_verse.dart';
import 'my_daily_verse_stat_tile.dart';

/// "Tu impacto" title with the totals of all the member's publications.
class MyDailyVersesHeader extends StatelessWidget {
  final MyDailyVersesTotals totals;

  const MyDailyVersesHeader({super.key, required this.totals});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tiles = [
      (totals.publishedCount, 'Publicados'),
      (totals.uniqueViewers, 'Personas alcanzadas'),
      (totals.reactionsTotal, 'Reacciones'),
      (totals.commentsTotal, 'Comentarios'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr('TU IMPACTO'),
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.8, color: cs.onSurfaceVariant),
        ),
        const SizedBox(height: 6),
        Text(
          context.tr('Gracias por sembrar la Palabra'),
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 2.3,
          children: [
            for (final (value, label) in tiles)
              MyDailyVerseStatTile(value: value, label: context.tr(label)),
          ],
        ),
      ],
    );
  }
}
