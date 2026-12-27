import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/friend_challenge.dart';
import '../../../providers/friend_challenge_provider.dart';
import '../../../screens/daily_challenge/daily_challenge_routes.dart';
import '../../../screens/daily_challenge/friends/friends_challenge_screen.dart';
import '../../games/stage/game_ghost_button.dart';
import '../../games/stage/game_panel_title.dart';
import 'friend_final_figures.dart';
import 'friend_final_scene.dart';
import 'friend_labels.dart';
import 'friend_layout.dart';
import 'friend_main_button.dart';
import 'friend_pane_scope.dart';
import 'friend_players_table.dart';
import 'friend_teams_table.dart';

/// The end: the winner, the final table, a rematch and sharing.
class FriendFinalView extends StatelessWidget {
  final FriendChallengeDetail detail;

  const FriendFinalView({super.key, required this.detail});

  Future<void> _rematch(BuildContext context) async {
    final provider = context.read<FriendChallengeProvider>();
    final next = await provider.rematch();
    if (!context.mounted) return;
    if (next == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.tr(provider.actionError ?? ''))));
      return;
    }
    if (!FriendPaneScope.open(context, next.summary.id)) replaceDailyChallenge(context, FriendsChallengeScreen(challengeId: next.summary.id));
  }

  void _share(BuildContext context) {
    final d = detail;
    final text = d.winnerName == null
        ? FriendLabels.t(context, 'Terminó el reto «{name}» en IUMEC.', {'name': d.summary.name})
        : FriendLabels.t(context, '¡{winner} ganó el reto «{name}» en IUMEC!', {'winner': d.winnerName!, 'name': d.summary.name});
    SharePlus.instance.share(ShareParams(text: text));
  }

  @override
  Widget build(BuildContext context) {
    final d = detail;
    final busy = context.watch<FriendChallengeProvider>().busy;
    return FriendLayout(
      detail: d,
      height: 318,
      scene: (wide) => FriendFinalScene(detail: d, wide: wide),
      panel: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        FriendFinalFigures(detail: d),
        if (d.summary.isTeams)
          FriendTeamsTable(detail: d, last: true)
        else ...[
          GamePanelTitle(context.tr('Tabla final')),
          const SizedBox(height: 12),
          FriendPlayersTable(detail: d, last: true),
        ],
        const SizedBox(height: 7),
        if (d.can.rematch) ...[
          FriendMainButton(
            label: context.tr(d.summary.isTeams ? 'Revancha con los mismos equipos' : 'Revancha'),
            tone: LuminaFaithDesignSystem.friendCover(d.summary.cover),
            onPressed: busy ? null : () => _rematch(context),
          ),
          const SizedBox(height: 12),
        ],
        GameGhostButton(label: context.tr('Compartir resultado'), onPressed: () => _share(context)),
      ]),
    );
  }
}
