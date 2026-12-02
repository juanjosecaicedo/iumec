import 'package:material_ui/material_ui.dart';
import '../../../../domain/entities/worship_song_chart.dart';
import 'chart_text_style.dart';

/// "CORO ×2" and, under it, the team's note for the section. Compact view
/// hides the count; hidden details hide the note (the API leaves it out).
class ChartSectionHeader extends StatelessWidget {
  final String title;
  final WorshipChartSection? section;
  final bool compact;
  final ChartTextStyle style;

  const ChartSectionHeader({
    super.key,
    required this.title,
    required this.style,
    this.section,
    this.compact = false,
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
              if (!compact && repeat > 1) ...[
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
