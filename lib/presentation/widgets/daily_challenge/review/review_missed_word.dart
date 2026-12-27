import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';

/// "Pusiste nueva → Era cree", for a word missed in the passage.
class ReviewMissedWord extends StatelessWidget {
  final String given;
  final String expected;

  const ReviewMissedWord({super.key, required this.given, required this.expected});

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    final style = GamePalette.text(15, color: c.ink);
    Widget side(String label, String word, TextAlign align) => Expanded(
          child: Text.rich(
            TextSpan(text: '${context.tr(label)} ', children: [TextSpan(text: word, style: const TextStyle(fontWeight: FontWeight.w700))]),
            textAlign: align,
            style: style,
          ),
        );

    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(color: c.wrongSoft, borderRadius: BorderRadius.circular(18)),
        child: Row(children: [
          side('Pusiste', given.trim().isEmpty ? '—' : given, TextAlign.start),
          const SizedBox(width: 10),
          Icon(Icons.arrow_forward_rounded, size: 20, color: c.ink),
          const SizedBox(width: 10),
          side('Era', expected, TextAlign.end),
        ]),
      ),
    );
  }
}
