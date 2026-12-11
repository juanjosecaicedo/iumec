import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../providers/daily_challenge_game_provider.dart';
import '../../providers/daily_challenge_provider.dart';
import '../../widgets/daily_challenge/adaptive/challenge_breakpoints.dart';
import '../../widgets/daily_challenge/adaptive/challenge_module_nav.dart';
import '../../widgets/daily_challenge/adaptive/challenge_sections.dart';
import 'daily_challenge_badges_screen.dart';
import 'daily_challenge_groups_screen.dart';
import 'daily_challenge_hub_screen.dart';
import 'daily_challenge_league_screen.dart';
import 'daily_challenge_missions_screen.dart';
import 'daily_challenge_ranking_screen.dart';
import 'daily_challenge_streak_screen.dart';
import 'friends/friends_home_screen.dart';

/// The daily challenge as a whole. On phones and portrait tablets it is the
/// hub, and each part opens as its own screen. On landscape tablets the parts
/// are chips above the content, and on computers a side menu; picking one
/// shows it in place.
class DailyChallengeModuleScreen extends StatefulWidget {
  const DailyChallengeModuleScreen({super.key});

  @override
  State<DailyChallengeModuleScreen> createState() => _DailyChallengeModuleScreenState();
}

class _DailyChallengeModuleScreenState extends State<DailyChallengeModuleScreen> {
  ChallengeSection _section = ChallengeSection.today;

  void _open(ChallengeSection section) => setState(() => _section = section);

  Widget _screen(ChallengeSection section) => switch (section) {
        ChallengeSection.today => const DailyChallengeHubScreen(),
        ChallengeSection.streak => const DailyChallengeStreakScreen(),
        ChallengeSection.missions => const DailyChallengeMissionsScreen(),
        ChallengeSection.league => const DailyChallengeLeagueScreen(),
        ChallengeSection.ranking => const DailyChallengeRankingScreen(),
        ChallengeSection.groups => const DailyChallengeGroupsScreen(),
        ChallengeSection.badges => const DailyChallengeBadgesScreen(),
        ChallengeSection.friends => const FriendsHomeScreen(),
      };

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<DailyChallengeGameProvider>().progress;
    final ranking = context.watch<DailyChallengeProvider>().today?.settings.rankingVisible ?? false;

    return LayoutBuilder(builder: (context, constraints) {
      final window = ChallengeBreakpoints.of(constraints.maxWidth);
      if (window == ChallengeWindow.compact || window == ChallengeWindow.medium) return const DailyChallengeHubScreen();

      final sections = visibleChallengeSections(progress, ranking: ranking);
      final current = sections.contains(_section) ? _section : ChallengeSection.today;
      final page = ChallengeSectionScope(
        onOpen: _open,
        child: KeyedSubtree(key: ValueKey(current), child: _screen(current)),
      );

      return Material(
        color: Theme.of(context).colorScheme.surface,
        child: window == ChallengeWindow.large
            ? Row(children: [
                ChallengeSideNav(sections: sections, current: current, onSelect: _open),
                const VerticalDivider(width: 1),
                Expanded(child: page),
              ])
            : Column(children: [
                ChallengeSectionTabs(sections: sections, current: current, onSelect: _open),
                const Divider(height: 1),
                Expanded(child: page),
              ]),
      );
    });
  }
}
