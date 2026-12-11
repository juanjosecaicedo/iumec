import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/word_search_play.dart';

/// The words to find; found ones turn green and are struck through.
class WsWordChips extends StatelessWidget {
  final List<WordSearchWordItem> words;
  final bool Function(String word) isFound;

  const WsWordChips({super.key, required this.words, required this.isFound});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final w in words)
          Builder(builder: (context) {
            final found = isFound(w.word);
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: found ? cs.primaryContainer : cs.surface,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: found ? cs.primaryContainer : cs.outline),
              ),
              child: Text(
                w.display.toUpperCase(),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: found ? cs.primary : cs.onSurface,
                  decoration: found ? TextDecoration.lineThrough : null,
                  decorationColor: cs.primary,
                ),
              ),
            );
          }),
      ],
    );
  }
}
