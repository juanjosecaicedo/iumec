import 'package:material_ui/material_ui.dart';
import '../../../core/game_audio/game_sound.dart';
import '../../../core/l10n/app_strings.dart';
import 'game_feel.dart';

/// Turns the games' sound effects on and off, for the top of a game.
class GameSoundButton extends StatelessWidget {
  final Color? color;

  const GameSoundButton({super.key, this.color});

  @override
  Widget build(BuildContext context) {
    final sound = GameFeel.sound;
    if (sound == null) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: sound,
      builder: (context, _) {
        final on = sound.settings.effects;
        return IconButton(
          color: color,
          tooltip: context.tr(on ? 'Silenciar los efectos' : 'Activar los efectos'),
          icon: Icon(on ? Icons.volume_up_rounded : Icons.volume_off_rounded),
          onPressed: () {
            sound.toggleEffects();
            GameFeel.play(GameSound.tap);
          },
        );
      },
    );
  }
}
