import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';
import '../../games/art/emblem_art.dart';
import '../../games/art/game_svg.dart';
import '../league/challenge_league_emblem.dart';

/// The member's division on a white shield: the wheat for Espiga and the
/// emblem of its league for the rest.
class HubLeagueShield extends StatelessWidget {
  final int level;

  const HubLeagueShield({super.key, required this.level});

  static const _wheat = 3;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 58,
        height: 65,
        child: Stack(alignment: const Alignment(0, -.2), children: [
          const GameSvg(leagueShield, viewBox: leagueShieldGrid, width: 58, height: 65),
          if (level == _wheat)
            const GameSvg(leagueWheat, viewBox: leagueShieldGrid, width: 58, height: 65)
          else
            ChallengeLeagueEmblem(level: level, size: 42),
        ]),
      );
}
