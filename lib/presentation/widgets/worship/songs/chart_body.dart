import 'package:material_ui/material_ui.dart';
import '../../../../core/utils/chordpro_parser.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_song_chart.dart';
import 'chart_line_view.dart';
import 'chart_text_style.dart';

/// The chord chart: sections as headers, lines with chords over the lyrics.
class ChartBody extends StatelessWidget {
  final WorshipSongChart chart;
  final ScrollController controller;

  const ChartBody({super.key, required this.chart, required this.controller});

  Widget _item(ChartItem item, ChartTextStyle style) => switch (item) {
    ChartSection(:final title) => Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Text(title.toUpperCase(), style: style.section),
    ),
    ChartBlank() => const SizedBox(height: 6),
    ChartLine() => ChartLineView(line: item, style: style),
  };

  @override
  Widget build(BuildContext context) {
    final items = ChordProParser.parse(chart.content);
    final style = ChartTextStyle.of(context, chart);
    if (items.isEmpty) {
      return Center(
        child: Text(context.tr('Esta canción aún no tiene letra.')),
      );
    }
    final wide = MediaQuery.sizeOf(context).width >= 600;
    final children = [for (final i in items) _item(i, style)];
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
