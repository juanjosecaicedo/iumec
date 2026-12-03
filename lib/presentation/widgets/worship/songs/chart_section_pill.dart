import 'package:material_ui/material_ui.dart';
import '../../../../core/utils/section_abbr.dart';
import 'chart_part_badge.dart';

/// "(V1) Verso 1 ×2" sitting on a card's border.
class ChartSectionPill extends StatelessWidget {
  final String title;
  final int repeat;
  final bool active;

  const ChartSectionPill({super.key, required this.title, this.repeat = 1, this.active = false});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final ink = active ? cs.primary : cs.onSurface;
    return Container(
      height: 32,
      padding: const EdgeInsets.only(left: 3, right: 12),
      decoration: BoxDecoration(
        color: active ? cs.primaryContainer : cs.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: active ? cs.primary : cs.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ChartPartBadge(label: sectionAbbr(title), color: ink, size: 24),
          const SizedBox(width: 8),
          Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: ink)),
          if (repeat > 1) ...[
            const SizedBox(width: 6),
            ChartRepeatTag(repeat: repeat),
          ],
        ],
      ),
    );
  }
}
