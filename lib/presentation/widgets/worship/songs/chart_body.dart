import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/utils/chart_blocks.dart';
import '../../../../domain/entities/worship_song_chart.dart';
import 'chart_line_view.dart';
import 'chart_parts.dart';
import 'chart_section_card.dart';
import 'chart_text_style.dart';

/// The chord chart: each section in a card with its name on the border, lines
/// with chords over the lyrics. Built whole (not lazily) so a part can be
/// jumped to from the structure bar.
class ChartBody extends StatelessWidget {
  final WorshipSongChart chart;
  final List<ChartBlock> blocks;
  final ChartParts parts;

  const ChartBody({
    super.key,
    required this.chart,
    required this.blocks,
    required this.parts,
  });

  /// Cards are matched to [WorshipSongChart.sections] in order.
  List<Widget> _children(ChartTextStyle style, int? active) => [
    for (final b in blocks)
      if (b.title == null)
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [for (final l in b.lines) ChartLineView(line: l, style: style)],
          ),
        )
      else
        ChartSectionCard(
          key: parts.keyFor(b.part),
          title: b.title!,
          section: chart.sectionAt(b.part, b.title!),
          style: style,
          active: active == b.part,
          lines: [for (final l in b.lines) ChartLineView(line: l, style: style)],
        ),
  ];

  @override
  Widget build(BuildContext context) {
    if (blocks.isEmpty) {
      return Center(child: Text(context.tr('Esta canción aún no tiene letra.')));
    }
    final style = ChartTextStyle.of(context, chart);
    final twoColumns = chart.twoColumns && MediaQuery.sizeOf(context).width >= 600;
    return SingleChildScrollView(
      controller: parts.scroll,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      child: ValueListenableBuilder<int?>(
        valueListenable: parts.active,
        builder: (context, active, _) {
          final children = _children(style, active);
          if (!twoColumns) {
            return Column(crossAxisAlignment: CrossAxisAlignment.start, children: children);
          }
          final half = (children.length / 2).ceil();
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Column(children: children.sublist(0, half))),
              const SizedBox(width: 24),
              Expanded(child: Column(children: children.sublist(half))),
            ],
          );
        },
      ),
    );
  }
}
