import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/friend_challenge.dart';
import '../../../providers/friend_challenge_provider.dart';
import '../../games/game_sound_button.dart';
import '../../games/stage/game_beams.dart';
import '../../games/stage/game_stage_bar.dart';
import '../../games/stage/game_stage_layout.dart';
import 'friend_challenge_menu.dart';
import 'friend_pane_scope.dart';

/// A friend challenge in any of its moments, in the color of its cover.
class FriendLayout extends StatelessWidget {
  final FriendChallengeDetail detail;
  final double height;
  final Widget Function(bool wide) scene;
  final Widget panel;

  /// Instead of the name of the challenge.
  final String? title;

  const FriendLayout({super.key, required this.detail, required this.height, required this.scene, required this.panel, this.title});

  @override
  Widget build(BuildContext context) => GameStageLayout(
        color: LuminaFaithDesignSystem.friendCover(detail.summary.cover),
        height: height,
        fromTop: true,
        onRefresh: () => context.read<FriendChallengeProvider>().load(detail.summary.id, silent: true),
        bar: GameStageBar(
          title: title ?? detail.summary.name,
          back: !FriendPaneScope.inPane(context),
          actions: [
            if (detail.me.accepted) FriendChallengeMenu(detail: detail),
            const GameSoundButton(color: Colors.white),
          ],
        ),
        backdrop: const GameBeams(),
        scene: scene,
        panel: panel,
      );
}
