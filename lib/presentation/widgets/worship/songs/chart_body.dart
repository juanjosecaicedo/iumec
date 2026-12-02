import 'package:material_ui/material_ui.dart';
import '../../../../core/utils/chart_sections.dart';
import '../../../../core/utils/chordpro_parser.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_song_chart.dart';
import 'chart_line_view.dart';
import 'chart_section_header.dart';
import 'chart_text_style.dart';

/// The chord chart: sections as headers, lines with chords over the lyrics.
class ChartBody extends StatelessWidget {
  final WorshipSongChart chart;
  final ScrollController controller;

  const ChartBody({super.key, required this.chart, required this.controller});

  /// Headers are matched to [WorshipSongChart.sections] in order.
  List<Widget> _children(List<ChartItem> items, ChartTextStyle style) {
    var index = 0;
    return [
      for (final item in items)
        switch (item) {
          ChartSection(:final title) => ChartSectionHeader(
            title: title,
            section: chart.sectionAt(index++, title),
            style: style,
          ),
          ChartBlank() => const SizedBox(height: 6),
          ChartLine() => ChartLineView(line: item, style: style),
        },
    ];
  }

  @override
  Widget build(BuildContext context) {
    final items = expandRepeatedSections(
      ChordProParser.parse(chart.content),
    );
    final style = ChartTextStyle.of(context, chart);
    if (items.isEmpty) {
      return Center(
        child: Text(context.tr('Esta canción aún no tiene letra.')),
      );
    }
    final wide = MediaQuery.sizeOf(context).width >= 600;
    final children = _children(items, style);
    if (!(chart.twoColumns && wide)) {
      return ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: children,
      );
    }
    final half = (children.length / 2).ceil();
    return SingleChildScrollView(
      controller: controller,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children.sublist(0, half),
            ),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children.sublist(half),
            ),
          ),
        ],
      ),
    );
  }
}
