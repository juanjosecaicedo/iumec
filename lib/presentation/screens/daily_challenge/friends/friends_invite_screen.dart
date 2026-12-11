import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/friend_challenge.dart';
import '../../../providers/friend_challenge_provider.dart';
import '../../../widgets/daily_challenge/friends/friend_invite_body.dart';
import '../../../widgets/daily_challenge/friends/friend_labels.dart';
import '../../../widgets/daily_challenge/friends/friend_step_header.dart';
import '../daily_challenge_routes.dart';
import 'friends_challenge_screen.dart';
import '../../../widgets/daily_challenge/adaptive/challenge_breakpoints.dart';

/// Step 2 of 2 (or "Invitar a más"): teammates and, in teams, rival captains.
/// With a [draft] it creates the challenge; otherwise it invites to the one on screen.
class FriendsInviteScreen extends StatefulWidget {
  final FriendChallengeDraft? draft;

  const FriendsInviteScreen({super.key, this.draft});

  @override
  State<FriendsInviteScreen> createState() => _FriendsInviteScreenState();
}

class _FriendsInviteScreenState extends State<FriendsInviteScreen> {
  final Map<int, String> _team = {};
  final Map<int, String> _rivals = {};

  Future<void> _submit() async {
    final provider = context.read<FriendChallengeProvider>();
    final nav = Navigator.of(context);
    final draft = widget.draft;
    if (draft != null) {
      final created = await provider.create(draft, _team.keys.toList(), _rivals.keys.toList());
      if (created == null) return _error(provider);
      nav
        ..pop()
        ..pop()
        ..push(dailyChallengeRoute(FriendsChallengeScreen(challengeId: created.summary.id)));
      return;
    }
    var ok = true;
    if (_team.isNotEmpty) ok = await provider.invite(_team.keys.toList());
    if (ok && _rivals.isNotEmpty) ok = await provider.invite(_rivals.keys.toList(), asCaptains: true);
    if (!ok) return _error(provider);
    if (mounted) nav.pop();
  }

  void _error(FriendChallengeProvider provider) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.tr(provider.actionError ?? ''))));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FriendChallengeProvider>();
    final detail = widget.draft == null ? provider.detail.value : null;
    final total = _team.length + _rivals.length;
    final cta = widget.draft != null
        ? FriendLabels.t(context, total == 1 ? 'Crear reto y enviar 1 invitación' : 'Crear reto y enviar {n} invitaciones', {'n': total})
        : FriendLabels.t(context, total == 1 ? 'Enviar 1 invitación' : 'Enviar {n} invitaciones', {'n': total});

    return Scaffold(
      appBar: AppBar(
        title: widget.draft != null
            ? FriendStepHeader(step: 2, title: widget.draft!.name, subtitle: context.tr('Paso 2 de 2 · Invitar'))
            : Text(context.tr('Invitar a más')),
      ),
      body: ChallengeReadable(child: FriendInviteBody(
        draft: widget.draft,
        detail: detail,
        team: _team,
        rivals: _rivals,
        onChanged: () => setState(() {}),
      )),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          FilledButton(
            onPressed: provider.busy || (widget.draft == null && total == 0) ? null : _submit,
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
            child: provider.busy ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.5)) : Text(cta),
          ),
          const SizedBox(height: 6),
          Text(context.tr('Les llega un push y un email. Nadie entra sin aceptar.'), style: const TextStyle(fontSize: 12)),
        ]),
      ),
    );
  }
}
