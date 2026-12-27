import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../games/game_sound_switches.dart';
import 'ws_card.dart';

/// Covers the grid while the level is paused, with the sound settings.
class WsPausedCard extends StatelessWidget {
  final VoidCallback onResume;

  const WsPausedCard({super.key, required this.onResume});

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: WsCard(
        color: LuminaFaithDesignSystem.wordSky(context).card,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            // Small phones: the grid's square may be shorter than this.
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(context.tr('En pausa'), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  const GameSoundSwitches(),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: onResume,
                    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                    child: Text(context.tr('Seguir jugando')),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
