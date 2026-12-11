import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/friend_challenge.dart';
import '../../../providers/friend_challenge_provider.dart';
import '../../../widgets/daily_challenge/friends/friend_challenge_menu.dart';
import '../../../widgets/daily_challenge/friends/friend_final_view.dart';
import '../../../widgets/daily_challenge/friends/friend_invitation_view.dart';
import '../../../widgets/daily_challenge/friends/friend_live_solo_view.dart';
import '../../../widgets/daily_challenge/friends/friend_live_teams_view.dart';
import '../../../widgets/daily_challenge/friends/friend_lobby_view.dart';
import '../../../widgets/daily_challenge/friends/friend_status_view.dart';
import '../../../widgets/daily_challenge/challenge_message_view.dart';
import '../daily_challenge_routes.dart';
import 'friends_invite_screen.dart';
import '../../../widgets/daily_challenge/adaptive/challenge_breakpoints.dart';

/// One friend challenge: the invitation, the teams forming, the live
/// standings with nudges, or the result, depending on where it is.
class FriendsChallengeScreen extends StatefulWidget {
  final int challengeId;

  const FriendsChallengeScreen({super.key, required this.challengeId});

  @override
  State<FriendsChallengeScreen> createState() => _FriendsChallengeScreenState();
}

class _FriendsChallengeScreenState extends State<FriendsChallengeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load({bool silent = false}) => context.read<FriendChallengeProvider>().load(widget.challengeId, silent: silent);

  Future<void> _invite() async {
    await pushDailyChallenge(context, const FriendsInviteScreen());
    if (mounted) await _load(silent: true);
  }

  Widget _body(FriendChallengeDetail d) {
    if (!d.me.accepted && d.stage != FriendStage.cancelled) return FriendInvitationView(detail: d);
    return switch (d.stage) {
      FriendStage.lobby => FriendLobbyView(detail: d, onInvite: _invite),
      FriendStage.active => d.summary.isTeams ? FriendLiveTeamsView(detail: d) : FriendLiveSoloView(detail: d),
      FriendStage.finished => FriendFinalView(detail: d),
      _ => FriendStatusView(detail: d),
    };
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FriendChallengeProvider>();
    final d = provider.detail.value;
    final error = provider.detail.error;

    return Scaffold(
      appBar: AppBar(
        title: Text(d?.summary.name ?? context.tr('Reto entre amigos'), overflow: TextOverflow.ellipsis),
        actions: [if (d != null && d.me.accepted) FriendChallengeMenu(detail: d)],
      ),
      body: ChallengeReadable(child: d != null
          ? RefreshIndicator(onRefresh: () => _load(silent: true), child: _body(d))
          : error != null
              ? ChallengeMessageView(icon: Icons.emoji_events_outlined, title: context.tr(error), onRetry: () => _load())
              : const Center(child: CircularProgressIndicator())),
    );
  }
}
