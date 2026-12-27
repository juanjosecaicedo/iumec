import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/word_search_map.dart';
import '../../games/stage/game_button.dart';

/// Plays the member's next level, or says what is missing for it.
class WsMapPlayButton extends StatelessWidget {
  final WordSearchLevelRef? next;
  final VoidCallback onPressed;

  const WsMapPlayButton({super.key, required this.next, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    final level = next;
    final playable = level != null && level.playable;
    final label = level == null
        ? context.tr('Pronto habrá más niveles')
        : playable
            ? context.tr('Jugar nivel {n}').replaceAll('{n}', '${level.number}')
            : context.tr('Te faltan {n} ★ para el siguiente mundo').replaceAll('{n}', '${level.starsMissing}');
    return IgnorePointer(
      ignoring: !playable,
      child: GameButton(
        label: label,
        height: 60,
        radius: 20,
        fontSize: playable ? 18 : 16,
        weight: FontWeight.w800,
        color: playable ? c.ink : c.card,
        textColor: playable ? c.card : c.muted,
        onPressed: onPressed,
      ),
    );
  }
}
