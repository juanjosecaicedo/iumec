import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/my_daily_verse.dart';
import 'detail_section_card.dart';

/// How many people opened each story (verse → video → summary).
class StoryFunnelCard extends StatelessWidget {
  final MyDailyVerse item;

  const StoryFunnelCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final stats = item.stats!;
    final base = stats.story1Viewers > 0 ? stats.story1Viewers : stats.uniqueViewers;
    final rows = [
      ('1 · ${context.tr('Versículo')}', stats.story1Viewers),
      if (item.verse.hasVideo) ('2 · ${context.tr('Video')}', stats.story2Viewers),
      if (item.hasSummary) ('${item.verse.hasVideo ? 3 : 2} · ${context.tr('Resumen')}', stats.story3Viewers),
    ];
    return DetailSectionCard(
      title: context.tr('Recorrido de historias'),
      children: [
        for (final (label, value) in rows) _FunnelRow(label: label, value: value, base: base),
      ],
    );
  }
}

class _FunnelRow extends StatelessWidget {
  final String label;
  final int value;
  final int base;

  const _FunnelRow({required this.label, required this.value, required this.base});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final pct = base > 0 ? (value / base).clamp(0.0, 1.0) : 0.0;
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(child: Text(label, style: const TextStyle(fontSize: 13))),
            Text('$value', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            SizedBox(
              width: 48,
              child: Text(
                '${(pct * 100).round()}%',
                textAlign: TextAlign.right,
                style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
              ),
            ),
          ]),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: pct,
              minHeight: 6,
              backgroundColor: cs.surfaceContainer,
              valueColor: AlwaysStoppedAnimation(cs.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}
