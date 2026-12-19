import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/daily_verse_engagement.dart';

/// Option A divided footer metrics strip for DailyVerseHomeCard.
class DailyVerseHomeMetricsBar extends StatelessWidget {
  final DailyVerseEngagementSummary summary;

  const DailyVerseHomeMetricsBar({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.only(top: 12),
      decoration: BoxDecoration(border: Border(top: BorderSide(color: cs.outlineVariant))),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 6,
        children: [
          Wrap(
            spacing: 14,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _MetricCounter(
                icon: LucideIcons.heart,
                count: summary.reactionsTotal,
                label: context.tr('Reacciones'),
                active: summary.myReaction != null,
              ),
              _MetricCounter(
                icon: LucideIcons.messageCircle,
                count: summary.commentsCount,
                label: context.tr('Comentarios'),
              ),
              _MetricCounter(
                icon: LucideIcons.share2,
                count: summary.sharesCount,
                label: context.tr('Compartidos'),
              ),
            ],
          ),
          Text(
            context.tr('Interacciones de hoy'),
            style: TextStyle(color: cs.onSurfaceVariant, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _MetricCounter extends StatelessWidget {
  final IconData icon;
  final int count;
  final String label;
  final bool active;

  const _MetricCounter({required this.icon, required this.count, required this.label, this.active = false});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final fg = active ? cs.primary : cs.onSurfaceVariant;
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: fg),
        const SizedBox(width: 5),
        Text(
          '$count',
          style: TextStyle(
            color: fg,
            fontSize: 12,
            fontWeight: active ? FontWeight.w600 : FontWeight.w500,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
    return Semantics(
      label: '$label: $count',
      child: active
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(999)),
              child: row,
            )
          : row,
    );
  }
}
