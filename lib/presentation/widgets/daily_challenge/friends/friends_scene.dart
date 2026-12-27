import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/friend_challenge.dart';
import '../../games/art/game_cup.dart';
import '../../games/motion/game_animated.dart';
import '../../games/motion/game_move.dart';
import '../../games/stage/game_fit.dart';
import 'friend_labels.dart';

/// How many challenges are running and the invitations left to answer.
class FriendsScene extends StatelessWidget {
  final FriendChallengeList list;
  final bool wide;

  const FriendsScene({super.key, required this.list, required this.wide});

  @override
  Widget build(BuildContext context) {
    final running = list.challenges.where((c) => c.stage == FriendStage.active).length;
    final forming = list.challenges.where((c) => c.stage == FriendStage.lobby || c.stage == FriendStage.pending).length;
    final waiting = list.invitations.length;
    final title = running > 0
        ? FriendLabels.t(context, running == 1 ? '1 reto en marcha' : '{n} retos en marcha', {'n': running})
        : forming > 0
            ? FriendLabels.t(context, forming == 1 ? '1 reto por empezar' : '{n} retos por empezar', {'n': forming})
            : FriendLabels.t(context, 'Tus retos');
    final text = FriendLabels.t(context, waiting == 1 ? '1 invitación por responder' : '{n} invitaciones por responder', {'n': waiting});

    return GameFit(
      width: 360,
      child: Row(children: [
        const SizedBox(width: 6),
        Expanded(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: GamePalette.title(25, height: 1.2, color: Colors.white)),
            if (waiting > 0) Text(text, style: GamePalette.text(14, weight: FontWeight.w600, color: Colors.white)),
          ]),
        ),
        const SizedBox(width: 14),
        GameAnimated(GameMove.pop, child: GameCup(size: wide ? 120 : 92)),
      ]),
    );
  }
}
