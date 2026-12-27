import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge_groups.dart';
import '../../games/motion/game_animated.dart';
import '../../games/motion/game_move.dart';
import '../../games/stage/game_bar.dart';
import '../../games/stage/game_fit.dart';
import 'cell_house.dart';

/// The member's cell: its house, its place and who answered today.
class CellScene extends StatelessWidget {
  final ChallengeGroupStanding group;
  final bool wide;

  const CellScene({super.key, required this.group, required this.wide});

  @override
  Widget build(BuildContext context) {
    final g = group;
    final today = context
        .tr('{done} de {total} ya respondieron hoy')
        .replaceAll('{done}', '${g.answeredToday}')
        .replaceAll('{total}', '${g.membersCount}');

    return GameFit(
      width: 360,
      child: Transform.scale(
        scale: wide ? 1.25 : 1,
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          CellHouse(members: g.membersCount, lit: g.answeredToday),
          const SizedBox(width: 12),
          Expanded(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              GameAnimated(GameMove.pop, child: Text('${g.rank}.º', style: GamePalette.title(46, height: 48 / 46, color: Colors.white))),
              Text(g.name, maxLines: 3, overflow: TextOverflow.ellipsis, style: GamePalette.text(17, weight: FontWeight.w700, height: 21 / 17, color: Colors.white)),
              const SizedBox(height: 3),
              Text(today, style: GamePalette.text(14, height: 19 / 14, color: Colors.white)),
              // Too many for the windows: how many answered, as a bar.
              if (g.membersCount > CellHouse.most) ...[
                const SizedBox(height: 6),
                GameBar(value: g.answeredToday / g.membersCount, color: GamePalette.goldLight, track: GamePalette.cellDeep),
              ],
            ]),
          ),
        ]),
      ),
    );
  }
}
