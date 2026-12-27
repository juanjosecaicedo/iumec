import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';

/// "(eterna." → "(", "eterna" and ".": the signs stay out of the color.
(String, String, String) splitWord(String text) {
  final m = RegExp(r'^([^\p{L}\p{N}]*)(.*?)([^\p{L}\p{N}]*)$', unicode: true).firstMatch(text);
  return m == null ? ('', text, '') : (m[1]!, m[2]!, m[3]!);
}

/// A hidden word of the passage once checked.
class ReviewWord extends StatelessWidget {
  final String text;
  final bool right;
  final TextStyle style;

  const ReviewWord({super.key, required this.text, required this.right, required this.style});

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    final (before, word, after) = splitWord(text);
    return Semantics(
      label: '$text ${context.tr(right ? 'Acertaste' : 'Fallaste')}',
      excludeSemantics: true,
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (before.isNotEmpty) Text(before, style: style),
        Flexible(
          child: Container(
            constraints: const BoxConstraints(minHeight: 32),
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 2),
            decoration: BoxDecoration(color: right ? c.right : c.wrong, borderRadius: BorderRadius.circular(10)),
            child: Text(word, style: style.copyWith(fontWeight: FontWeight.w800, color: Colors.white)),
          ),
        ),
        if (after.isNotEmpty) Text(after, style: style),
      ]),
    );
  }
}
