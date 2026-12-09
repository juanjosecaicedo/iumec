import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/friend_challenge_provider.dart';
import '../../../widgets/daily_challenge/friends/friend_challenge_tile.dart';
import '../../../widgets/daily_challenge/friends/friend_invitation_card.dart';
import '../../../widgets/daily_challenge/friends/friend_labels.dart';
import '../../../widgets/daily_challenge/game/challenge_async_body.dart';
import '../daily_challenge_routes.dart';
import 'friends_challenge_screen.dart';
import 'friends_create_screen.dart';

/// Friend challenges: pending invitations, the member's challenges and "Crear un reto".
class FriendsHomeScreen extends StatefulWidget {
  const FriendsHomeScreen({super.key});

  @override
  State<FriendsHomeScreen> createState() => _FriendsHomeScreenState();
}

class _FriendsHomeScreenState extends State<FriendsHomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<FriendChallengeProvider>().loadList());
  }

  Future<void> _open(Widget screen) async {
    await pushDailyChallenge(context, screen);
    if (mounted) await context.read<FriendChallengeProvider>().loadList(silent: true);
  }

  Future<void> _decline(int id) async {
    final provider = context.read<FriendChallengeProvider>();
    await provider.load(id, silent: true);
    final ok = await provider.respond(accept: false);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok ? context.tr('Rechazaste la invitación.') : context.tr(provider.actionError ?? '')),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final provider = context.watch<FriendChallengeProvider>();

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Retos entre amigos'))),
      body: ChallengeAsyncBody(
        data: provider.list,
        onRefresh: () => provider.loadList(),
        builder: (list) => [
          Text(
            context.tr('Arma tu equipo, reta a otros y compitan con las preguntas del reto diario. Gana el mejor promedio.'),
            style: TextStyle(fontSize: 14, height: 1.5, color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 14),
          for (final invitation in list.invitations) ...[
            FriendInvitationCard(
              invitation: invitation,
              onOpen: () => _open(FriendsChallengeScreen(challengeId: invitation.id)),
              onDecline: provider.busy ? () {} : () => _decline(invitation.id),
            ),
            const SizedBox(height: 14),
          ],
          if (list.challenges.isNotEmpty) ...[
            Text(context.tr('Tus retos'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
          ],
          for (final c in list.challenges) ...[
            FriendChallengeTile(challenge: c, onTap: () => _open(FriendsChallengeScreen(challengeId: c.id))),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 6),
          FilledButton.icon(
            onPressed: list.canCreate ? () => _open(const FriendsCreateScreen()) : null,
            icon: const Icon(Icons.add),
            label: Text(context.tr('Crear un reto')),
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
          ),
          const SizedBox(height: 8),
          Text(
            FriendLabels.t(context, 'Puedes crear hasta {c} retos activos y estar en {j} a la vez.',
                {'c': list.rules.maxCreated, 'j': list.rules.maxJoined}),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
