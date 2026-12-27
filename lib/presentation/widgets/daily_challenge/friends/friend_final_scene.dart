import 'package:material_ui/material_ui.dart';
import '../../../../core/game_audio/game_sound.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/friend_challenge.dart';
import '../../games/art/game_cup.dart';
import '../../games/game_feel.dart';
import '../../games/motion/game_animated.dart';
import '../../games/motion/game_move.dart';
import '../../games/stage/game_fit.dart';
import '../motion/challenge_confetti.dart';
import 'friend_labels.dart';

/// Who won. For the winners the cup comes with confetti, and touching it
/// celebrates again with its sound.
class FriendFinalScene extends StatefulWidget {
  final FriendChallengeDetail detail;
  final bool wide;

  const FriendFinalScene({super.key, required this.detail, required this.wide});

  @override
  State<FriendFinalScene> createState() => _FriendFinalSceneState();
}

class _FriendFinalSceneState extends State<FriendFinalScene> {
  static const _confetti = [GamePalette.gold, LuminaFaithDesignSystem.flameOuter, GamePalette.mint, Colors.white];
  int _plays = 0;

  void _again() {
    final won = widget.detail.iWon;
    GameFeel.solo(won ? GameSound.victory : GameSound.tap);
    if (won) GameFeel.strong();
    setState(() => _plays++);
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.detail;
    final wide = widget.wide;
    final title = d.winnerName == null
        ? context.tr('Terminó sin ganador')
        : d.iWon && !d.summary.isTeams
            ? context.tr('¡Ganaste!')
            : FriendLabels.t(context, d.summary.isTeams ? '¡{name} ganaron!' : '¡Ganó {name}!', {'name': d.winnerName!});

    return Stack(children: [
      GameFit(
        width: 360,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Semantics(
            button: true,
            label: context.tr('Celebrar otra vez'),
            child: InkResponse(onTap: _again, child: GameAnimated(GameMove.pop, playId: _plays, child: GameCup(size: wide ? 180 : 128))),
          ),
          const SizedBox(height: 8),
          Text(title, textAlign: TextAlign.center, style: GamePalette.title(wide ? 40 : 29, height: 1.15, color: Colors.white)),
          if (d.iWon) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(color: GamePalette.goldLight, borderRadius: BorderRadius.circular(99)),
              child: Text(
                context.tr('Suma para tu insignia «Campeón entre amigos»'),
                textAlign: TextAlign.center,
                style: GamePalette.text(13, weight: FontWeight.w700, color: GamePalette.inkOnWhite),
              ),
            ),
          ],
        ]),
      ),
      if (d.iWon)
        Positioned.fill(
          child: IgnorePointer(
            child: ChallengeConfetti(
              key: ValueKey(_plays),
              delay: const Duration(milliseconds: 450),
              colors: _confetti,
              child: const SizedBox.expand(),
            ),
          ),
        ),
    ]);
  }
}
