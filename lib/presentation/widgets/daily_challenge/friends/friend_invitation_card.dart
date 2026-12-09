import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/friend_challenge.dart';
import '../game/challenge_game_card.dart';
import 'friend_cover.dart';
import 'friend_labels.dart';

/// A pending invitation, highlighted on top of the list.
class FriendInvitationCard extends StatelessWidget {
  final FriendChallengeSummary invitation;
  final VoidCallback onOpen;
  final VoidCallback onDecline;

  const FriendInvitationCard({super.key, required this.invitation, required this.onOpen, required this.onDecline});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final i = invitation;
    final text = i.asCaptain
        ? FriendLabels.t(context, '{who} te reta a capitanear un equipo · empieza el {date}', {'who': i.invitedBy ?? '', 'date': FriendLabels.day(context, i.startsOn)})
        : i.isTeams
            ? FriendLabels.t(context, '{who} te invita a su equipo {team} · empieza el {date}',
                {'who': i.invitedBy ?? '', 'team': i.teamName ?? '', 'date': FriendLabels.day(context, i.startsOn)})
            : FriendLabels.t(context, '{who} te invita · empieza el {date}', {'who': i.invitedBy ?? '', 'date': FriendLabels.day(context, i.startsOn)});

    return ChallengeGameCard(
      highlighted: true,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(context.tr('Invitación nueva'), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: cs.primary)),
        const SizedBox(height: 10),
        Row(children: [
          FriendCover(cover: i.cover, width: 56, height: 56, iconSize: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(i.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              Text(text, style: TextStyle(fontSize: 13, height: 1.35, color: cs.onSurfaceVariant)),
            ]),
          ),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: FilledButton(onPressed: onOpen, child: Text(context.tr('Ver invitación')))),
          const SizedBox(width: 8),
          Expanded(child: OutlinedButton(onPressed: onDecline, child: Text(context.tr('No, gracias')))),
        ]),
      ]),
    );
  }
}
