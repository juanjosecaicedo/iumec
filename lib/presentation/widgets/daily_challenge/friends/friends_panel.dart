import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/friend_challenge.dart';
import '../../games/motion/game_animated.dart';
import '../../games/motion/game_move.dart';
import '../../games/stage/game_button.dart';
import '../../games/stage/game_panel_title.dart';
import 'friend_challenge_tile.dart';
import 'friend_invitation_card.dart';
import 'friend_labels.dart';
import 'friends_empty.dart';

/// Invitations, the member's challenges and "Crear un reto"; with none, how
/// they are played.
class FriendsPanel extends StatelessWidget {
  final FriendChallengeList list;
  final bool busy;
  final ValueChanged<int> onOpen;
  final ValueChanged<int> onDecline;
  final VoidCallback onCreate;

  const FriendsPanel({super.key, required this.list, required this.busy, required this.onOpen, required this.onDecline, required this.onCreate});

  @override
  Widget build(BuildContext context) {
    final empty = list.invitations.isEmpty && list.challenges.isEmpty;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (empty) const FriendsHowTo(),
      for (final i in list.invitations) ...[
        FriendInvitationCard(invitation: i, onOpen: () => onOpen(i.id), onDecline: busy ? null : () => onDecline(i.id)),
        const SizedBox(height: 14),
      ],
      if (list.challenges.isNotEmpty) ...[
        GamePanelTitle(context.tr('Tus retos')),
        const SizedBox(height: 12),
        for (final (n, c) in list.challenges.indexed) ...[
          GameAnimated(
            GameMove.up,
            key: ValueKey(c.id),
            delay: Duration(milliseconds: 80 * n.clamp(0, 6)),
            child: FriendChallengeTile(challenge: c, onTap: () => onOpen(c.id)),
          ),
          const SizedBox(height: 12),
        ],
      ],
      const SizedBox(height: 4),
      GameButton(
        label: context.tr('Crear un reto'),
        icon: Icons.add,
        color: GamePalette.rust,
        textColor: Colors.white,
        height: 56,
        radius: 18,
        fontSize: 17,
        weight: FontWeight.w800,
        onPressed: list.canCreate ? onCreate : null,
      ),
      const SizedBox(height: 12),
      Text(
        FriendLabels.t(context, 'Puedes crear hasta {c} retos activos y estar en {j} a la vez.', {'c': list.rules.maxCreated, 'j': list.rules.maxJoined}),
        textAlign: TextAlign.center,
        style: GamePalette.text(13, color: GamePalette.of(context).muted),
      ),
    ]);
  }
}
