import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/word_search_map.dart';
import '../../daily_challenge/motion/challenge_confetti.dart';
import '../../games/art/emblem_art.dart';
import '../../games/art/game_svg.dart';
import '../../games/motion/game_animated.dart';
import '../../games/motion/game_move.dart';
import '../ws_star_text.dart';

/// How the padlock of the next world is.
enum WsLockLook { closed, shaking, breaking, gone }

/// The padlock across the trail; it breaks in two when the world opens.
class WsMapLock extends StatelessWidget {
  final WsLockLook look;

  const WsMapLock({super.key, required this.look});

  static const Size size = padlockGrid;

  @override
  Widget build(BuildContext context) {
    Widget art(List<GameShape> shapes) => GameSvg(shapes, viewBox: padlockGrid, width: size.width, height: size.height);
    return IgnorePointer(
      child: SizedBox.fromSize(
        size: size,
        child: switch (look) {
          WsLockLook.gone => null,
          WsLockLook.breaking => ChallengeConfetti(
              delay: Duration.zero,
              colors: LuminaFaithDesignSystem.wordTones,
              child: Stack(clipBehavior: Clip.none, children: [
                GameAnimated(GameMove.fallLeft, child: art(padlockLeft)),
                GameAnimated(GameMove.fallRight, child: art(padlockRight)),
              ]),
            ),
          _ => GameAnimated(GameMove.shake, play: look == WsLockLook.shaking, child: art(padlock)),
        },
      ),
    );
  }
}

/// The sign beside the padlock: the next world and what it takes to enter.
class WsMapSign extends StatelessWidget {
  final WordSearchWorldSummary world;
  final bool open;
  final VoidCallback? onTap;

  const WsMapSign({super.key, required this.world, required this.open, this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    final needs = open
        ? context.tr('¡Ya puedes entrar!')
        : world.starsMissing > 0
            ? context.tr('Te faltan {n} ★ para entrar').replaceAll('{n}', '${world.starsMissing}')
            : context.tr('Tienes {n} ★').replaceAll('{n}', '${world.starsRequired}');
    return Material(
      color: c.card,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
              context.tr('Mundo {n} · {title}').replaceAll('{n}', '${world.order}').replaceAll('{title}', world.title),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GamePalette.text(14, weight: FontWeight.w700, color: c.ink),
            ),
            const SizedBox(height: 1),
            WsStarText(needs, style: GamePalette.text(13, color: c.muted)),
          ]),
        ),
      ),
    );
  }
}
