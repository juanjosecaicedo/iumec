import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../providers/daily_challenge_game_provider.dart';
import '../../../screens/daily_challenge/competition/daily_challenge_competition_screen.dart';
import '../../../screens/daily_challenge/daily_challenge_badges_screen.dart';
import '../../../screens/daily_challenge/daily_challenge_groups_screen.dart';
import '../../../screens/daily_challenge/daily_challenge_league_screen.dart';
import '../../../screens/daily_challenge/daily_challenge_missions_screen.dart';
import '../../../screens/daily_challenge/daily_challenge_routes.dart';
import '../../../screens/daily_challenge/daily_challenge_streak_screen.dart';
import '../../../screens/daily_challenge/friends/friends_challenge_screen.dart';
import '../../../screens/daily_challenge/friends/friends_home_screen.dart';
import '../adaptive/challenge_sections.dart';
import '../competition/competition_hub_card.dart';
import '../friends/friends_hub_card.dart';
import 'challenge_badges_row.dart';
import 'challenge_league_group_tiles.dart';
import 'challenge_missions_card.dart';
import 'challenge_streak_card.dart';

/// The game around today's questions: streak, competition, friend challenges, missions, league, cell and badges.
/// Each part appears only when the church has it turned on.
class ChallengeGameSections extends StatelessWidget {
  const ChallengeGameSections({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<DailyChallengeGameProvider>().progress;
    if (progress == null) return const SizedBox.shrink();
    void open(Widget screen) => pushDailyChallenge(context, screen);
    // On tablets and computers the module's sections open in place.
    void go(ChallengeSection section, Widget screen) {
      if (!ChallengeSectionScope.open(context, section)) open(screen);
    }

    final parts = <Widget>[
      ChallengeStreakCard(streak: progress.streak, onTap: () => go(ChallengeSection.streak, const DailyChallengeStreakScreen())),
      if (progress.competition != null)
        CompetitionHubCard(
          competition: progress.competition!,
          onTap: () => open(DailyChallengeCompetitionScreen(competitionId: progress.competition!.id)),
        ),
      if (progress.friends != null)
        FriendsHubCard(
          progress: progress.friends!,
          onOpen: () => progress.friends!.featuredIsInvitation && progress.friends!.featured != null
              ? open(FriendsChallengeScreen(challengeId: progress.friends!.featured!.id))
              : go(ChallengeSection.friends, const FriendsHomeScreen()),
        ),
      if (progress.missions.enabled && progress.missions.daily.isNotEmpty)
        ChallengeMissionsCard(missions: progress.missions, onTap: () => go(ChallengeSection.missions, const DailyChallengeMissionsScreen())),
      ChallengeLeagueGroupTiles(
        league: progress.league,
        group: progress.group,
        onLeague: () => go(ChallengeSection.league, const DailyChallengeLeagueScreen()),
        onGroup: () => go(ChallengeSection.groups, const DailyChallengeGroupsScreen()),
      ),
      if (progress.badges.enabled)
        ChallengeBadgesRow(badges: progress.badges, onTap: () => go(ChallengeSection.badges, const DailyChallengeBadgesScreen())),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final part in parts) ...[part, const SizedBox(height: 12)],
      ],
    );
  }
}
