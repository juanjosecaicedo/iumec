import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge_progress.dart';
import '../../games/art/chest_art.dart';
import '../../games/art/game_svg.dart';
import '../../games/motion/game_animated.dart';
import '../../games/motion/game_move.dart';
import '../../games/stage/game_bar.dart';
import 'hub_card.dart';

/// Today's missions in short and the chest they open; it shakes once the day
/// is [done], until it is opened.
class HubMissionsCard extends StatelessWidget {
  final ChallengeMissions missions;
  final bool done;

  /// Whether the member already opened today's chest.
  final bool touched;
  final VoidCallback onTap;

  const HubMissionsCard({super.key, required this.missions, required this.done, required this.touched, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final chest = missions.chestOpened
        ? context.tr(touched ? 'Cofre abierto' : '¡El cofre está listo! Toca para abrirlo')
        : context
            .tr('{done} de {total} · el cofre trae +{points}')
            .replaceAll('{done}', '${missions.chestCompleted}')
            .replaceAll('{total}', '${missions.chestTotal}')
            .replaceAll('{points}', '${missions.chestPoints}');

    return HubCard(
      color: GamePalette.teal,
      onTap: onTap,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(context.tr('Misiones de hoy'), style: GamePalette.text(17, weight: FontWeight.w700, color: Colors.white)),
              Text(chest, style: GamePalette.text(13, color: Colors.white)),
            ]),
          ),
          const SizedBox(width: 12),
          GameAnimated(GameMove.jig, play: missions.chestOpened ? !touched : done, child: const GameSvg(smallChest, viewBox: smallChestGrid, width: 64, height: 56)),
        ]),
        for (final mission in missions.daily) ...[const SizedBox(height: 11), _mission(context, mission)],
      ]),
    );
  }

  Widget _mission(BuildContext context, ChallengeMission m) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(child: Text(m.title, style: GamePalette.text(14, weight: FontWeight.w600, color: Colors.white))),
          const SizedBox(width: 8),
          Text(m.completed ? context.tr('Lista') : '${m.progress}/${m.goal}', style: GamePalette.text(14, weight: FontWeight.w700, color: Colors.white)),
        ]),
        const SizedBox(height: 5),
        GameBar(
          value: m.completed ? 1 : m.ratio,
          least: .03,
          height: 9,
          color: m.completed ? GamePalette.goldLight : GamePalette.mint,
          track: GamePalette.tealTrack,
        ),
      ]);
}
