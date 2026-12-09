import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/friend_challenge.dart';
import '../game/challenge_game_card.dart';
import 'friend_cover.dart';
import 'friend_labels.dart';

/// "Retos entre amigos" in the hub: a new invitation, the challenge running
/// or, with none, the invitation to create one.
class FriendsHubCard extends StatelessWidget {
  final FriendsProgress progress;
  final VoidCallback onOpen;

  const FriendsHubCard({super.key, required this.progress, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final f = progress.featured;
    final invite = progress.featuredIsInvitation;
    final label = invite
        ? context.tr('Invitación nueva')
        : progress.ongoing > 0
            ? FriendLabels.t(context, progress.ongoing == 1 ? '{n} reto en curso' : '{n} retos en curso', {'n': progress.ongoing})
            : context.tr('Retos entre amigos');
    final title = f?.name ?? context.tr('Reta a tus amigos');
    final text = f == null
        ? context.tr('Arma tu equipo, reta a otros y compitan con las preguntas del reto diario.')
        : invite
            ? FriendLabels.t(context, '{who} te invita · empieza el {date}', {'who': f.invitedBy ?? '', 'date': FriendLabels.day(context, f.startsOn)})
            : FriendLabels.status(context, f);

    return ChallengeGameCard(
      highlighted: invite,
      onTap: onOpen,
      padding: const EdgeInsets.all(14),
      child: Row(children: [
        FriendCover(cover: f?.cover ?? 'flame'),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: invite ? cs.primary : cs.onSurfaceVariant)),
            Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800), overflow: TextOverflow.ellipsis),
            Text(text, style: TextStyle(fontSize: 13, height: 1.35, color: cs.onSurfaceVariant), maxLines: 2, overflow: TextOverflow.ellipsis),
          ]),
        ),
        Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
      ]),
    );
  }
}
