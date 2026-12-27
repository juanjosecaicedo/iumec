import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/friend_challenge.dart';
import '../../games/stage/game_figures.dart';
import 'friend_labels.dart';

/// What the member's team did, or the member on their own. Nothing when the
/// team could not compete.
class FriendFinalFigures extends StatelessWidget {
  final FriendChallengeDetail detail;

  const FriendFinalFigures({super.key, required this.detail});

  @override
  Widget build(BuildContext context) {
    final team = detail.myTeam;
    final me = (team?.members ?? detail.players).where((p) => p.isMe).firstOrNull;
    if (me == null || (team?.disqualified ?? false)) return const SizedBox.shrink();
    final rank = detail.me.rank ?? me.rank;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GameFigures([
        if (team != null) ...[
          (color: GamePalette.blue, value: FriendLabels.points(team.average), label: context.tr('Promedio')),
          (color: GamePalette.amber, value: '+${team.bonus}', label: context.tr('Bono')),
          (color: GamePalette.teal, value: '${me.points}', label: context.tr('Tu aporte')),
        ] else ...[
          (color: GamePalette.blue, value: rank == null ? '–' : '$rank.º', label: context.tr('Puesto')),
          (color: GamePalette.amber, value: '${me.points}', label: context.tr('Puntos')),
        ],
      ]),
    );
  }
}
