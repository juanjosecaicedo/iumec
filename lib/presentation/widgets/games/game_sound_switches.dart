import 'package:material_ui/material_ui.dart';
import '../../../core/game_audio/game_sound.dart';
import '../../../core/l10n/app_strings.dart';
import 'game_feel.dart';

/// Effects, music and vibration of the games, each with its own switch.
class GameSoundSwitches extends StatelessWidget {
  const GameSoundSwitches({super.key});

  @override
  Widget build(BuildContext context) {
    final sound = GameFeel.sound;
    if (sound == null) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: sound,
      builder: (context, _) {
        final settings = sound.settings;
        return Column(mainAxisSize: MainAxisSize.min, children: [
          _row(context, 'Efectos de sonido', settings.effects, () {
            sound.toggleEffects();
            GameFeel.play(GameSound.tap);
          }),
          _row(context, 'Música', settings.music, sound.toggleMusic),
          _row(context, 'Vibración', settings.vibration, () {
            sound.toggleVibration();
            GameFeel.light();
          }),
        ]);
      },
    );
  }

  Widget _row(BuildContext context, String label, bool value, VoidCallback onToggle) => MergeSemantics(
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onToggle,
          child: SizedBox(
            height: 48,
            child: Row(children: [
              const SizedBox(width: 8),
              Expanded(child: Text(context.tr(label), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600))),
              Switch(value: value, onChanged: (_) => onToggle()),
            ]),
          ),
        ),
      );
}
