import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/worship_song_chart.dart';
import 'chart_section_pill.dart';
import 'chart_text_style.dart';

/// A section inside a rounded border, its name in a pill on the top edge:
/// abbreviation, name and ×N. The team's note opens the card. The part being
/// read is drawn in the active (green) colors.
class ChartSectionCard extends StatelessWidget {
  final String title;
  final WorshipChartSection? section;
  final ChartTextStyle style;
  final bool active;
  final List<Widget> lines;

  const ChartSectionCard({
    super.key,
    required this.title,
    required this.style,
    required this.lines,
    this.section,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final note = section?.note;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: 16),
            padding: const EdgeInsets.fromLTRB(14, 26, 14, 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
              border: Border.all(
                color: active ? cs.primary : cs.outlineVariant,
                width: active ? 1.5 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (note != null && note.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Icon(Icons.edit_note, size: 16, color: style.note.color),
                        const SizedBox(width: 6),
                        Expanded(child: Text(note, style: style.note)),
                      ],
                    ),
                  ),
                ...lines,
              ],
            ),
          ),
          Positioned(
            top: 0,
            left: 12,
            child: ChartSectionPill(
              title: title,
              repeat: section?.repeat ?? 1,
              active: active,
            ),
          ),
        ],
      ),
    );
  }
}
