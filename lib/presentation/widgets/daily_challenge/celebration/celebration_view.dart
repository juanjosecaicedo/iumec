import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge_progress.dart';
import '../../games/motion/game_animated.dart';
import '../../games/motion/game_move.dart';
import '../game/challenge_celebration_actions.dart';
import '../motion/challenge_confetti.dart';
import 'celebration_look.dart';
import 'celebration_picture.dart';
import 'celebration_rays.dart';

/// One celebration in the color of its screen: the picture over the beams,
/// what happened and what it gives. It fills the screen, or takes only what
/// it needs in a [dialog].
class CelebrationView extends StatelessWidget {
  final ChallengeEvent event;
  final bool dialog;

  const CelebrationView({super.key, required this.event, this.dialog = false});

  static const _confetti = [GamePalette.gold, LuminaFaithDesignSystem.flameOuter, GamePalette.mint, Colors.white];

  @override
  Widget build(BuildContext context) {
    final look = CelebrationLook.of(context, event);
    final calm = CelebrationLook.calm(event);
    final body = Column(mainAxisSize: MainAxisSize.min, children: [
      Stack(alignment: Alignment.center, clipBehavior: Clip.none, children: [
        if (!calm) const Positioned(left: -400, right: -400, top: -180, bottom: -180, child: OverflowBox(maxWidth: 620, maxHeight: 620, child: CelebrationRays())),
        ChallengeConfetti(
          play: !calm,
          delay: const Duration(milliseconds: 300),
          colors: _confetti,
          child: CelebrationPicture(event: event),
        ),
      ]),
      const SizedBox(height: 14),
      Text(look.kicker, textAlign: TextAlign.center, style: GamePalette.text(15, weight: FontWeight.w700, color: Colors.white)),
      const SizedBox(height: 14),
      GameAnimated(
        GameMove.pop,
        delay: const Duration(milliseconds: 300),
        child: Text(look.title, textAlign: TextAlign.center, style: GamePalette.title(34, height: 40 / 34, color: Colors.white)),
      ),
      const SizedBox(height: 14),
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 300),
        child: Text(look.text, textAlign: TextAlign.center, style: GamePalette.text(16, height: 1.5, color: Colors.white)),
      ),
      if (look.prize != null) ...[
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(99)),
          child: Text(look.prize!, style: GamePalette.text(16, weight: FontWeight.w700, color: GamePalette.inkOnWhite)),
        ),
      ],
    ]);
    final actions = ChallengeCelebrationActions(event: event);

    return Material(
      color: look.color,
      clipBehavior: Clip.hardEdge,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 22),
        child: dialog
            ? SingleChildScrollView(clipBehavior: Clip.none, child: Column(mainAxisSize: MainAxisSize.min, children: [body, const SizedBox(height: 28), actions]))
            : SafeArea(
                child: Column(children: [
                  Expanded(child: Center(child: SingleChildScrollView(clipBehavior: Clip.none, child: body))),
                  const SizedBox(height: 14),
                  actions,
                ]),
              ),
      ),
    );
  }
}
