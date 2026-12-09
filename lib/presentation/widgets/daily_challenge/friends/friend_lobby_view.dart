import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/friend_challenge.dart';
import '../game/challenge_game_card.dart';
import 'friend_labels.dart';
import 'friend_leave_button.dart';
import 'friend_team_card.dart';

/// Before the start: the countdown, the teams (or players) forming and invitations.
class FriendLobbyView extends StatelessWidget {
  final FriendChallengeDetail detail;
  final VoidCallback onInvite;

  const FriendLobbyView({super.key, required this.detail, required this.onInvite});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final d = detail;
    final days = d.summary.daysToStart ?? 0;

    return ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 28), children: [
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: cs.surfaceContainer, borderRadius: BorderRadius.circular(18)),
        child: Row(children: [
          SizedBox(
            width: 56,
            child: Column(children: [
              Text('$days', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
              Text(context.tr(days == 1 ? 'día' : 'días'), style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
            ]),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(FriendLabels.t(context, 'Empieza el {date}', {'date': FriendLabels.day(context, d.summary.startsOn)}),
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              Text(context.tr('Ese día se cierran los equipos y arranca el conteo de puntos.'),
                  style: TextStyle(fontSize: 13, height: 1.35, color: cs.onSurfaceVariant)),
            ]),
          ),
        ]),
      ),
      const SizedBox(height: 14),
      if (d.summary.isTeams)
        for (final (i, team) in d.teams.indexed) ...[FriendTeamCard(team: team, index: i, size: d.teamSize), const SizedBox(height: 12)]
      else
        ChallengeGameCard(
          child: Text(
            [...d.players.map((p) => p.isMe ? context.tr('Tú') : p.name), ...d.pendingPlayers.map((p) => FriendLabels.t(context, '{name} · invitado', {'name': p.name}))].join(', '),
            style: const TextStyle(fontSize: 14, height: 1.5),
          ),
        ),
      for (final c in d.pendingCaptains)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(FriendLabels.t(context, 'Invitación enviada a {name} para capitanear un equipo.', {'name': c.name}),
              style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
        ),
      const SizedBox(height: 6),
      Row(children: [
        if (d.can.invite) ...[
          Expanded(child: FilledButton(onPressed: onInvite, style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)), child: Text(context.tr('Invitar a más')))),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: OutlinedButton(
            onPressed: () => SharePlus.instance.share(ShareParams(text: FriendLabels.t(context, 'Únete a mi reto «{name}» en IUMEC.', {'name': d.summary.name}))),
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
            child: Text(context.tr('Compartir')),
          ),
        ),
      ]),
      const SizedBox(height: 12),
      Text(
        context.tr('Un equipo con menos de 2 personas el día de inicio no compite; te avisaremos el día antes si falta gente. Puedes salir del reto hasta que empiece.'),
        style: TextStyle(fontSize: 12, height: 1.45, color: cs.onSurfaceVariant),
      ),
      if (d.can.leave || d.can.cancel) FriendLeaveButton(detail: d),
    ]);
  }
}
