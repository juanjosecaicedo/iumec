import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/friend_challenge.dart';
import 'friend_challenge_tile.dart';
import 'friend_invitation_card.dart';
import 'friend_labels.dart';

/// What the friend challenges list shows: the intro, invitations, the
/// member's challenges and "Crear un reto".
List<Widget> friendsHomeList(
  BuildContext context,
  FriendChallengeList list, {
  required bool busy,
  required ValueChanged<int> onOpen,
  required ValueChanged<int> onDecline,
  required VoidCallback onCreate,
}) {
  final cs = Theme.of(context).colorScheme;

  return [
    Text(
      context.tr('Arma tu equipo, reta a otros y compitan con las preguntas del reto diario. Gana el mejor promedio.'),
      style: TextStyle(fontSize: 14, height: 1.5, color: cs.onSurfaceVariant),
    ),
    const SizedBox(height: 14),
    for (final invitation in list.invitations) ...[
      FriendInvitationCard(
        invitation: invitation,
        onOpen: () => onOpen(invitation.id),
        onDecline: busy ? () {} : () => onDecline(invitation.id),
      ),
      const SizedBox(height: 14),
    ],
    if (list.challenges.isNotEmpty) ...[
      Text(context.tr('Tus retos'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
      const SizedBox(height: 10),
    ],
    for (final c in list.challenges) ...[
      FriendChallengeTile(challenge: c, onTap: () => onOpen(c.id)),
      const SizedBox(height: 10),
    ],
    const SizedBox(height: 6),
    FilledButton.icon(
      onPressed: list.canCreate ? onCreate : null,
      icon: const Icon(Icons.add),
      label: Text(context.tr('Crear un reto')),
      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
    ),
    const SizedBox(height: 8),
    Text(
      FriendLabels.t(context, 'Puedes crear hasta {c} retos activos y estar en {j} a la vez.', {'c': list.rules.maxCreated, 'j': list.rules.maxJoined}),
      textAlign: TextAlign.center,
      style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
    ),
  ];
}
