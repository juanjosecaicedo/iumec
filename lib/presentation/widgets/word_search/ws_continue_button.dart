import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/word_search_map.dart';

/// The main button of the map: continue with the next level, or what is missing.
class WsContinueButton extends StatelessWidget {
  final WordSearchLevelRef? next;
  final VoidCallback onPressed;

  const WsContinueButton({super.key, required this.next, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final level = next;
    final label = level == null
        ? context.tr('Pronto habrá más niveles')
        : level.playable
            ? context.tr('Continuar · Nivel {n}').replaceAll('{n}', '${level.number}')
            : context.tr('Te faltan {n} ★ para el siguiente mundo').replaceAll('{n}', '${level.starsMissing}');
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        decoration: BoxDecoration(border: Border(top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant))),
        child: FilledButton.icon(
          onPressed: level != null && level.playable ? onPressed : null,
          icon: const Icon(Icons.play_arrow_rounded),
          label: Text(label),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
        ),
      ),
    );
  }
}
