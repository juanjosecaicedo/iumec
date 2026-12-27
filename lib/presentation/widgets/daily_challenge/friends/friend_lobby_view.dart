import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/friend_challenge.dart';
import '../../games/stage/game_ghost_button.dart';
import 'friend_countdown.dart';
import 'friend_labels.dart';
import 'friend_layout.dart';
import 'friend_leave_button.dart';
import 'friend_main_button.dart';
import 'friend_seats.dart';
import 'friend_team_card.dart';

/// The days before it starts: the teams filling up, or who plays.
class FriendLobbyView extends StatelessWidget {
  final FriendChallengeDetail detail;
  final VoidCallback onInvite;

  const FriendLobbyView({super.key, required this.detail, required this.onInvite});

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    final d = detail;
    final tone = LuminaFaithDesignSystem.friendCover(d.summary.cover);
    const gap = SizedBox(height: 12);

    return FriendLayout(
      detail: d,
      height: 246,
      scene: (wide) => FriendCountdown(challenge: d.summary, wide: wide),
      panel: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (d.summary.isTeams)
          for (final team in d.teams) FriendTeamCard(team: team, size: d.teamSize, tone: tone)
        else ...[
          FriendSeats(ink: c.ink, size: d.maxParticipants, seats: [
            for (final p in d.players) (id: p.memberId, name: p.name, isMe: p.isMe, waiting: false),
            for (final p in d.pendingPlayers) (id: p.memberId, name: p.name, isMe: false, waiting: true),
          ]),
          const SizedBox(height: 10),
          Text(
            [
              for (final p in d.players) p.isMe ? context.tr('Tú') : p.name,
              for (final p in d.pendingPlayers) FriendLabels.t(context, '{name} · invitado', {'name': p.name}),
            ].join(', '),
            style: GamePalette.text(15, height: 1.5, color: c.ink),
          ),
          gap,
        ],
        for (final p in d.pendingCaptains) ...[
          Text(FriendLabels.t(context, 'Invitación enviada a {name} para capitanear un equipo.', {'name': p.name}), style: GamePalette.text(14, height: 20 / 14, color: c.muted)),
          gap,
        ],
        if (d.can.invite) ...[FriendMainButton(label: context.tr('Invitar a más'), tone: tone, onPressed: onInvite), gap],
        GameGhostButton(
          label: context.tr('Compartir'),
          onPressed: () => SharePlus.instance.share(ShareParams(text: FriendLabels.t(context, 'Únete a mi reto «{name}» en IUMEC.', {'name': d.summary.name}))),
        ),
        gap,
        Text(
          context.tr('Ese día se cierran los equipos y arranca el conteo de puntos. Puedes salir del reto hasta entonces.'),
          style: GamePalette.text(13, height: 19 / 13, color: c.muted),
        ),
        if (d.can.leave || d.can.cancel) FriendLeaveButton(detail: d),
      ]),
    );
  }
}
