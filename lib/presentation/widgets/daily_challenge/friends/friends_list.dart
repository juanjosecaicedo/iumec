import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/friend_challenge.dart';
import '../../games/game_sound_button.dart';
import '../../games/stage/game_beams.dart';
import '../../games/stage/game_stage_bar.dart';
import '../../games/stage/game_stage_layout.dart';
import 'friends_empty.dart';
import 'friends_panel.dart';
import 'friends_scene.dart';

/// The friend challenges of the member, or how they are played.
class FriendsList extends StatelessWidget {
  final FriendChallengeList list;
  final bool busy;
  final Future<void> Function() onRefresh;
  final ValueChanged<int> onOpen;
  final ValueChanged<int> onDecline;
  final VoidCallback onCreate;

  const FriendsList({super.key, required this.list, required this.busy, required this.onRefresh, required this.onOpen, required this.onDecline, required this.onCreate});

  @override
  Widget build(BuildContext context) {
    final empty = list.invitations.isEmpty && list.challenges.isEmpty;
    return GameStageLayout(
      color: GamePalette.rust,
      height: empty ? 324 : 212,
      fromTop: !empty,
      onRefresh: onRefresh,
      bar: const GameStageBar(title: 'Retos entre amigos', actions: [GameSoundButton(color: Colors.white)]),
      backdrop: const GameBeams(),
      scene: (wide) => empty ? const FriendsEmptyScene() : FriendsScene(list: list, wide: wide),
      panel: FriendsPanel(list: list, busy: busy, onOpen: onOpen, onDecline: onDecline, onCreate: onCreate),
    );
  }
}
