import 'package:material_ui/material_ui.dart';
import '../../../../core/utils/chordpro_parser.dart';
import 'chart_text_style.dart';

/// One chart line: each chord sits over the text that follows it, and the
/// pieces wrap together when the line is wider than the screen.
class ChartLineView extends StatelessWidget {
  final ChartLine line;
  final ChartTextStyle style;

  const ChartLineView({super.key, required this.line, required this.style});

  @override
  Widget build(BuildContext context) {
    if (!line.hasChords) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(line.plainText, style: style.lyrics),
      );
    }
    if (line.chordsOnly) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text.rich(
          TextSpan(
            children: [
              for (final s in line.segments) ...[
                if (s.chord.isNotEmpty)
                  TextSpan(text: s.chord, style: style.chord),
                TextSpan(text: s.text, style: style.lyrics),
              ],
            ],
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.end,
        children: [
          for (final s in line.segments)
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Text(
                    s.chord.isEmpty ? ' ' : s.chord,
                    style: style.chord,
                  ),
                ),
                if (s.text.isNotEmpty) Text(s.text, style: style.lyrics),
              ],
            ),
        ],
      ),
    );
  }
}
