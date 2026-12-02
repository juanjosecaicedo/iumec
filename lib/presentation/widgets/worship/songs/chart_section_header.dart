import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_song_chart.dart';
import 'chart_text_style.dart';

/// "CORO ×2" and, under it, the team's note for the section. In compact view a
/// section already shown above keeps only this header, marked "Igual que
/// arriba". Hidden details hide the note (the API leaves it out).
class ChartSectionHeader extends StatelessWidget {
  final String title;
  final WorshipChartSection? section;
  final bool collapsed;
  final ChartTextStyle style;

  const ChartSectionHeader({
    super.key,
    required this.title,
    required this.style,
    this.section,
    this.collapsed = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final repeat = section?.repeat ?? 1;
    final note = section?.note;
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(title.toUpperCase(), style: style.section),
              if (repeat > 1) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    color: cs.onSurface,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '×$repeat',
                    style: TextStyle(
                      fontSize: 11,
                      height: 18 / 11,
                      fontWeight: FontWeight.w700,
                      color: cs.surface,
                    ),
                  ),
                ),
              ],
              if (collapsed) ...[
                const SizedBox(width: 8),
                Icon(Icons.replay, size: 14, color: cs.onSurfaceVariant),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    context.tr('Igual que arriba'),
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (note != null && note.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                children: [
                  Icon(Icons.edit_note, size: 16, color: style.note.color),
                  const SizedBox(width: 6),
                  Expanded(child: Text(note, style: style.note)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
