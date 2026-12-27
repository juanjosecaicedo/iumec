import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/friend_challenge.dart';
import '../../../providers/friend_challenge_provider.dart';
import '../../games/stage/game_ghost_button.dart';
import 'friend_envelope.dart';
import 'friend_input.dart';
import 'friend_invitation_details.dart';
import 'friend_labels.dart';
import 'friend_layout.dart';
import 'friend_main_button.dart';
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
    final c = GamePalette.of(context);
    final d = widget.detail;
    final tone = LuminaFaithDesignSystem.friendCover(d.summary.cover);
    final busy = context.watch<FriendChallengeProvider>().busy;
    final open = d.can.respond;
    final words = {'who': d.me.invitedBy, 'team': d.me.teamName ?? ''};
    final teams = d.summary.isTeams;
    final invite = d.me.asCaptain
        ? '{who} te reta a capitanear un equipo en este reto.'
        : teams
            ? '{who} te invita a su equipo {team}.'
            : '{who} te invita a este reto.';
    final join = d.me.asCaptain ? 'Aceptar y armar mi equipo' : (teams ? 'Unirme a {team}' : 'Unirme al reto');

    return FriendLayout(
      detail: d,
      title: 'Invitación',
      height: 322,
      scene: (wide) => FriendEnvelope(cover: d.summary.cover, name: d.summary.name, text: FriendLabels.t(context, invite, words), wide: wide),
      panel: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        FriendInvitationDetails(detail: d),
        if (d.me.asCaptain && open) ...[
          FriendLabel(context.tr('Nombre de tu equipo')),
          TextField(controller: _team, maxLength: 40, decoration: friendInput(context, context.tr('Ej.: Los Levitas'), focus: tone)),
        ],
        const SizedBox(height: 12),
        if (open) ...[
          FriendMainButton(label: FriendLabels.t(context, join, words), tone: tone, onPressed: busy ? null : () => _answer(true)),
          const SizedBox(height: 12),
          GameGhostButton(label: context.tr('No, gracias'), onPressed: busy ? null : () => _answer(false)),
        ] else
          Text(context.tr('Esta invitación ya no se puede responder.'), textAlign: TextAlign.center, style: GamePalette.text(15, color: c.muted)),
      ]),
    );
  }
}
