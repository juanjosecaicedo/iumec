import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/friend_challenge.dart';
import '../../../providers/friend_challenge_provider.dart';
import '../../../widgets/daily_challenge/friends/friend_invite_panel.dart';
import '../../../widgets/daily_challenge/friends/friend_invite_plan.dart';
import '../../../widgets/daily_challenge/friends/friend_invite_scene.dart';
import '../../../widgets/daily_challenge/friends/friend_send_bar.dart';
import '../../../widgets/daily_challenge/friends/friend_step_bar.dart';
import '../../../widgets/games/game_sound_button.dart';
import '../../../widgets/games/stage/game_beams.dart';
import '../../../widgets/games/stage/game_stage_bar.dart';
import '../../../widgets/games/stage/game_stage_layout.dart';
import '../daily_challenge_routes.dart';
import 'friends_challenge_screen.dart';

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
  bool _rivalsTab = false;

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
    final draft = widget.draft;
    final plan = FriendInvitePlan(draft: draft, detail: draft == null ? provider.detail.value : null, team: _team, rivals: _rivals);
    final rivals = plan.canRivals && (_rivalsTab || !plan.canTeam);
    final tone = LuminaFaithDesignSystem.friendCover(plan.cover);

    return Scaffold(
      body: GameStageLayout(
        color: tone,
        height: draft == null ? 232 : 252,
        fromTop: true,
        bar: draft != null
            ? FriendStepBar(step: 2, title: draft.name, kicker: context.tr('Paso 2 de 2'))
            : const GameStageBar(title: 'Invitar a más', actions: [GameSoundButton(color: Colors.white)]),
        backdrop: const GameBeams(),
        scene: (wide) => FriendInviteScene(plan: plan, rivals: rivals),
        panel: FriendInvitePanel(plan: plan, rivals: rivals, tone: tone, onSide: (v) => setState(() => _rivalsTab = v), onChanged: () => setState(() {})),
      ),
      bottomNavigationBar: FriendSendBar(total: plan.total, creating: draft != null, busy: provider.busy, tone: tone, onSend: _submit),
    );
  }
}
