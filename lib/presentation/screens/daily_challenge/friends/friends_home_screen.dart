import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/friend_challenge_provider.dart';
import '../../../widgets/daily_challenge/adaptive/challenge_breakpoints.dart';
import '../../../widgets/daily_challenge/friends/friend_pane_scope.dart';
import '../../../widgets/daily_challenge/friends/friends_list.dart';
import '../../../widgets/games/stage/game_stage_pending.dart';
import '../daily_challenge_routes.dart';
import 'friends_challenge_screen.dart';
import 'friends_create_screen.dart';

/// Friend challenges: pending invitations, the member's challenges and "Crear
/// un reto". On tablets and computers the chosen challenge shows beside the list.
class FriendsHomeScreen extends StatefulWidget {
  const FriendsHomeScreen({super.key});

  @override
  State<FriendsHomeScreen> createState() => _FriendsHomeScreenState();
}

class _FriendsHomeScreenState extends State<FriendsHomeScreen> {
  int? _selected;
  bool _wide = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<FriendChallengeProvider>().loadList());
  }

  Future<void> _push(Widget screen) async {
    await pushDailyChallenge(context, screen);
    if (mounted) await context.read<FriendChallengeProvider>().loadList(silent: true);
  }

  void _open(int id) {
    if (_wide) {
      setState(() => _selected = id);
    } else {
      _push(FriendsChallengeScreen(challengeId: id));
    }
  }

  void _closePane() {
    setState(() => _selected = null);
    context.read<FriendChallengeProvider>().loadList(silent: true);
  }

  Future<void> _decline(int id) async {
    final provider = context.read<FriendChallengeProvider>();
    await provider.load(id, silent: true);
    final ok = await provider.respond(accept: false);
    if (!mounted) return;
    if (_selected == id) _closePane();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok ? context.tr('Rechazaste la invitación.') : context.tr(provider.actionError ?? '')),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FriendChallengeProvider>();
    final value = provider.list.value;
    if (value == null) return GameStagePending(title: 'Retos entre amigos', data: provider.list, onRetry: provider.loadList);

    final empty = value.invitations.isEmpty && value.challenges.isEmpty;
    final list = FriendsList(list: value, busy: provider.busy, onRefresh: provider.loadList, onOpen: _open, onDecline: _decline, onCreate: () => _push(const FriendsCreateScreen()));

    return LayoutBuilder(builder: (context, constraints) {
      _wide = ChallengeBreakpoints.isWide(constraints.maxWidth);
      // With nothing to open, the list has the screen for itself.
      if (!_wide || empty) return Scaffold(body: list);

      final id = _selected ?? value.challenges.firstOrNull?.id ?? value.invitations.first.id;
      return Scaffold(
        body: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SizedBox(width: 360, child: list),
          const VerticalDivider(width: 1),
          Expanded(
            child: FriendPaneScope(
              onOpen: (next) => setState(() => _selected = next),
              onClose: _closePane,
              child: FriendsChallengeScreen(key: ValueKey(id), challengeId: id),
            ),
          ),
        ]),
      );
    });
  }
}
