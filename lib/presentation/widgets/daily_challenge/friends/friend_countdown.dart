import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/friend_challenge.dart';
import '../../games/art/game_flag.dart';
import '../../games/motion/game_animated.dart';
import '../../games/motion/game_move.dart';
import '../../games/stage/game_fit.dart';
import '../challenge_labels.dart';

/// The days left to start, between the flags of both sides.
class FriendCountdown extends StatelessWidget {
  final FriendChallengeSummary challenge;
  final bool wide;

  const FriendCountdown({super.key, required this.challenge, required this.wide});

  @override
  Widget build(BuildContext context) {
    final days = challenge.daysToStart ?? 0;
    return GameFit(
      width: 360,
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        const GameFlag(color: GamePalette.gold, size: 58),
        const SizedBox(width: 14),
        Flexible(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            GameAnimated(GameMove.pop, child: Text('$days', style: GamePalette.title(wide ? 96 : 68, height: 1.03, color: Colors.white))),
            Text(
              context.tr(days == 1 ? 'día para empezar' : 'días para empezar'),
              textAlign: TextAlign.center,
              style: GamePalette.text(17, weight: FontWeight.w700, color: Colors.white),
            ),
            const SizedBox(height: 2),
            Text(
              ChallengeLabels.today(context, challenge.startsOn),
              textAlign: TextAlign.center,
              style: GamePalette.text(14, weight: FontWeight.w600, color: Colors.white),
            ),
          ]),
        ),
        const SizedBox(width: 14),
        const GameFlag(color: GamePalette.mint, size: 58, flip: true),
      ]),
    );
  }
}
