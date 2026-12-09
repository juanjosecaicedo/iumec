import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/friend_challenge.dart';
import '../game/challenge_game_card.dart';
import 'friend_labels.dart';

/// Who invites, the teams so far (or players) and the rules of the challenge.
class FriendInvitationDetails extends StatelessWidget {
  final FriendChallengeDetail detail;

  const FriendInvitationDetails({super.key, required this.detail});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final d = detail;
    final who = d.me.invitedBy;
    final invite = d.me.asCaptain
        ? FriendLabels.t(context, '{who} te reta a capitanear un equipo en este reto.', {'who': who})
        : d.summary.isTeams
            ? FriendLabels.t(context, '{who} te invita a su equipo {team}.', {'who': who, 'team': d.me.teamName ?? ''})
            : FriendLabels.t(context, '{who} te invita a este reto.', {'who': who});
    final rules = [
      context.tr('Juegas con las preguntas del reto diario, nada extra.'),
      if (d.summary.isTeams)
        FriendLabels.t(context, 'Tu equipo suma el promedio de sus puntos y +{n} cada día que todos responden.', {'n': d.bonus})
      else
        context.tr('Cada quien suma sus propios puntos del reto diario.'),
      context.tr('Puedes salir del reto antes de que empiece.'),
    ];

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(invite, style: const TextStyle(fontSize: 15, height: 1.45, fontWeight: FontWeight.w600)),
      const SizedBox(height: 14),
      ChallengeGameCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(context.tr(d.summary.isTeams ? 'Equipos hasta ahora' : 'Quiénes juegan'), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          if (d.summary.isTeams)
            for (final t in d.teams)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(children: [
                  Container(width: 10, height: 10, decoration: BoxDecoration(shape: BoxShape.circle,
                      color: LuminaFaithDesignSystem.rankTone(context, (d.teams.indexOf(t) % 4) + 1)?.ink ?? cs.primary)),
                  const SizedBox(width: 10),
                  Expanded(child: Text(t.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600))),
                  Text(FriendLabels.t(context, '{n} de {max} · {captain}', {'n': t.members.length, 'max': d.teamSize, 'captain': t.captainName}),
                      style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
                ]),
              )
          else
            Text(d.players.map((p) => p.name).join(', '), style: TextStyle(fontSize: 14, color: cs.onSurfaceVariant)),
        ]),
      ),
      const SizedBox(height: 14),
      for (final r in rules)
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text('• $r', style: TextStyle(fontSize: 13, height: 1.45, color: cs.onSurfaceVariant)),
        ),
    ]);
  }
}
