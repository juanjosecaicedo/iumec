import 'chordpro_parser.dart';

/// Lines of a chart grouped by section; [title] is null for lines before the
/// first label.
class ChartBlock {
  final String? title;
  final List<ChartLine> lines;

  /// Position among the labeled blocks (the song's structure); -1 when unlabeled.
  final int part;

  const ChartBlock(this.title, this.lines, this.part);
}

/// The blocks a chart draws as cards. Blank lines inside a section are dropped,
/// since a card already sets it apart.
List<ChartBlock> chartBlocks(List<ChartItem> items) {
  final blocks = <ChartBlock>[];
  var part = 0;
  for (final item in items) {
    switch (item) {
      case ChartSection(:final title):
        blocks.add(ChartBlock(title, [], part++));
      case final ChartLine line:
        if (blocks.isEmpty) blocks.add(ChartBlock(null, [], -1));
        blocks.last.lines.add(line);
      case ChartBlank():
        break;
    }
  }
  return blocks;
}
