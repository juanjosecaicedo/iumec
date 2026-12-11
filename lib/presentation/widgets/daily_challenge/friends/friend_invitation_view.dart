import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/friend_challenge.dart';
import '../../../providers/friend_challenge_provider.dart';
import 'friend_banner.dart';
import 'friend_invitation_details.dart';
import 'friend_labels.dart';
import 'friend_pane_scope.dart';

/// An invitation: who invites, the teams so far, the rules, and join or decline.
/// A rival captain names their team before joining.
class FriendInvitationView extends StatefulWidget {
  final FriendChallengeDetail detail;

  const FriendInvitationView({super.key, required this.detail});

  @override
  State<FriendInvitationView> createState() => _FriendInvitationViewState();
}

class _FriendInvitationViewState extends State<FriendInvitationView> {
  final _team = TextEditingController();

  @override
  void dispose() {
    _team.dispose();
    super.dispose();
  }

  Future<void> _answer(bool accept) async {
    final provider = context.read<FriendChallengeProvider>();
    final ok = await provider.respond(accept: accept, teamName: _team.text.trim().isEmpty ? null : _team.text.trim());
    if (!mounted) return;
    final text = !ok ? provider.actionError ?? '' : (accept ? '¡Ya estás en el reto!' : 'Rechazaste la invitación.');
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.tr(text))));
    if (ok && !accept && !FriendPaneScope.close(context)) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.detail;
    final busy = context.watch<FriendChallengeProvider>().busy;
    final open = d.can.respond;
    final join = d.me.asCaptain
        ? context.tr('Aceptar y armar mi equipo')
        : FriendLabels.t(context, d.summary.isTeams ? 'Unirme a {team}' : 'Unirme al reto', {'team': d.me.teamName ?? ''});

    return ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 28), children: [
      FriendBanner(challenge: d.summary),
      const SizedBox(height: 16),
      FriendInvitationDetails(detail: d),
      if (d.me.asCaptain && open) ...[
        const SizedBox(height: 16),
        TextField(
          controller: _team,
          maxLength: 40,
          decoration: InputDecoration(labelText: context.tr('Nombre de tu equipo'), border: const OutlineInputBorder()),
        ),
      ],
      const SizedBox(height: 16),
      if (open) ...[
        FilledButton(
          onPressed: busy ? null : () => _answer(true),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
          child: Text(join),
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: busy ? null : () => _answer(false),
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
          child: Text(context.tr('No, gracias')),
        ),
      ] else
        Text(context.tr('Esta invitación ya no se puede responder.'), textAlign: TextAlign.center),
    ]);
  }
}
