import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/friend_challenge.dart';
import '../../games/stage/game_panel_title.dart';
import 'friend_facts.dart';
import 'friend_labels.dart';
import 'friend_seats.dart';
import 'friend_team_card.dart';

/// The rules of the challenge and who is in so far.
class FriendInvitationDetails extends StatelessWidget {
  final FriendChallengeDetail detail;

  const FriendInvitationDetails({super.key, required this.detail});

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    final d = detail;
    final teams = d.summary.isTeams;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      FriendFacts(detail: d),
      if (teams ? d.teams.isNotEmpty : d.players.isNotEmpty) ...[
        const SizedBox(height: 2),
        GamePanelTitle(context.tr(teams ? 'Equipos hasta ahora' : 'Quiénes juegan')),
        const SizedBox(height: 12),
      ],
      if (teams)
        for (final t in d.teams)
          _box(
            c,
            t.name,
            FriendLabels.t(context, '{n} de {max} · {captain}', {'n': t.members.length, 'max': d.teamSize, 'captain': t.captainName}),
            FriendSeats(seats: FriendTeamCard.seatsOf(t), size: d.teamSize, seatSize: 38, ink: c.ink),
          )
      else if (d.players.isNotEmpty)
        _box(
          c,
          d.players.map((p) => p.name).join(', '),
          FriendLabels.t(context, '{done} de {total}', {'done': d.players.length, 'total': d.maxParticipants}),
          FriendSeats(
            seats: [for (final p in d.players) (id: p.memberId, name: p.name, isMe: p.isMe, waiting: false)],
            size: d.maxParticipants,
            seatSize: 38,
            ink: c.ink,
          ),
        ),
    ]);
  }

  Widget _box(GameColors c, String title, String note, Widget seats) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(color: c.soft, borderRadius: BorderRadius.circular(18)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(title, style: GamePalette.text(16, weight: FontWeight.w700, color: c.ink))),
            const SizedBox(width: 8),
            Flexible(child: Text(note, textAlign: TextAlign.end, style: GamePalette.text(13, color: c.muted))),
          ]),
          const SizedBox(height: 8),
          seats,
        ]),
      );
}
