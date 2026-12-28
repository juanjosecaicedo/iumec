import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/di/injection.dart';
import '../../providers/daily_challenge_provider.dart';
import '../../providers/member_session_provider.dart';
import '../../providers/word_search_map_provider.dart';
import '../../screens/daily_challenge/daily_challenge_play.dart';
import '../../screens/daily_challenge/daily_challenge_routes.dart';
import '../../screens/daily_challenge/daily_challenge_shell_screen.dart';
import '../../screens/word_search/word_search_routes.dart';
import '../navigation_tab_indices.dart';
import 'home_games.dart';

/// The games on the home for identified members. Each one hides when its
/// module is off, it has nothing to play or it failed to load.
class HomeGamesSection extends StatefulWidget {
  const HomeGamesSection({super.key});

  @override
  State<HomeGamesSection> createState() => _HomeGamesSectionState();
}

class _HomeGamesSectionState extends State<HomeGamesSection> {
  int? _lastMemberId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final memberId = context.watch<MemberSessionProvider>().profile?.id;
    if (memberId == _lastMemberId) return;
    _lastMemberId = memberId;
    if (memberId == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      sl<DailyChallengeProvider>().load();
      sl<WordSearchMapProvider>().refresh();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_lastMemberId == null) return const SizedBox.shrink();
    final challenges = sl<DailyChallengeProvider>();
    final maps = sl<WordSearchMapProvider>();
    return ListenableBuilder(
      listenable: Listenable.merge([challenges, maps]),
      builder: (context, _) {
        final today = challenges.today;
        final hasChallenge = today != null && today.enabled && today.questions.isNotEmpty;
        final map = maps.map.value;
        final hasMap = map != null && (map.worlds.isNotEmpty || map.endless != null);
        if (!hasChallenge && !hasMap) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(top: 16),
          child: HomeGames(
            challenge: hasChallenge ? today : null,
            wordSearch: hasMap ? map : null,
            onOpenChallenge: () => NavigationShellScope.openOrPush(
              context,
              tabIndex: NavigationTabIndex.dailyChallenge,
              fallback: (_) => const DailyChallengeShellScreen(),
            ),
            onAnswer: () {
              final question = today?.current;
              if (question != null) pushDailyChallenge(context, dailyChallengePlayScreen(question));
            },
            onOpenWordSearch: () => openWordSearchMap(context),
          ),
        );
      },
    );
  }
}
