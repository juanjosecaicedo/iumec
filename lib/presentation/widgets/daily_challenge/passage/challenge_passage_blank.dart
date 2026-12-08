import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';

/// A blank filled from the word bank. Tapping a filled blank sends its word
/// back; the next blank to fill has a dark border.
class ChallengePassageBlank extends StatelessWidget {
  final int number;
  final String? word;
  final bool isNext;
  final int length;
  final VoidCallback? onClear;

  const ChallengePassageBlank({
    super.key,
    required this.number,
    required this.word,
    required this.isNext,
    required this.length,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final filled = word != null;
    final label = filled
        ? context.tr('Espacio {n}: {word}. Toca para quitarla').replaceAll('{n}', '${number + 1}').replaceAll('{word}', word!)
        : context.tr('Espacio {n} vacío').replaceAll('{n}', '${number + 1}');

    return Semantics(
      button: filled,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: filled ? onClear : null,
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          constraints: BoxConstraints(minWidth: (length * 9.0 + 20).clamp(56.0, 160.0), minHeight: 38),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: filled ? cs.surfaceContainer : cs.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isNext ? cs.onSurface : cs.outlineVariant,
              width: isNext ? 2 : 1,
            ),
          ),
          child: Text(word ?? '', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        ),
      ),
    );
  }
}
