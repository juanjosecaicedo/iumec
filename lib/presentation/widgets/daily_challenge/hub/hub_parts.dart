import 'package:material_ui/material_ui.dart';
import '../../../../domain/entities/daily_challenge.dart';
import '../../../../domain/entities/daily_challenge_groups.dart';
import '../../../../domain/entities/daily_challenge_summary.dart';
import '../../../screens/daily_challenge/competition/daily_challenge_competition_screen.dart';
import '../../../screens/daily_challenge/daily_challenge_badges_screen.dart';
import '../../../screens/daily_challenge/daily_challenge_groups_screen.dart';
import '../../../screens/daily_challenge/daily_challenge_league_screen.dart';
import '../../../screens/daily_challenge/daily_challenge_missions_screen.dart';
import '../../../screens/daily_challenge/daily_challenge_play.dart';
import '../../../screens/daily_challenge/daily_challenge_ranking_screen.dart';
import '../../../screens/daily_challenge/daily_challenge_result_screen.dart';
import '../../../screens/daily_challenge/daily_challenge_routes.dart';
import '../../../screens/daily_challenge/daily_challenge_streak_screen.dart';
import '../../../screens/daily_challenge/friends/friends_challenge_screen.dart';
import '../../../screens/daily_challenge/friends/friends_home_screen.dart';
import '../adaptive/challenge_sections.dart';
import '../competition/competition_hub_card.dart';
import 'hub_done_card.dart';
import 'hub_friends_card.dart';
import 'hub_missions_card.dart';
import 'hub_play_card.dart';
import 'hub_points_card.dart';
import 'hub_questions_card.dart';
import 'hub_streak_card.dart';
import 'hub_tiles.dart';

/// The parts of the hub, each one opening its screen. Those the church has
/// turned off are null.
class HubParts {
  final BuildContext context;
  final DailyChallengeToday today;
  final DailyChallengeStats stats;
  final ChallengeProgress? progress;
  final bool chestTouched;

  const HubParts({required this.context, required this.today, required this.stats, required this.progress, required this.chestTouched});

  void _open(Widget screen) => pushDailyChallenge(context, screen);

  /// On tablets and computers the module's sections open in place.
  void _go(ChallengeSection section, Widget screen) {
    if (!ChallengeSectionScope.open(context, section)) _open(screen);
  }

  void _question(DailyChallengeQuestion q) {
    final answer = q.answer;
    _open(answer == null ? dailyChallengePlayScreen(q) : DailyChallengeResultScreen(question: q, answer: answer));
  }

  Widget get hero {
    final current = today.current;
    return today.completed || current == null ? HubDoneCard(today: today) : HubPlayCard(today: today, question: current, onPlay: () => _question(current));
  }

  Widget get questions => HubQuestionsCard(today: today, onOpen: _question);

  Widget? get streak =>
      progress == null ? null : HubStreakCard(streak: progress!.streak, onTap: () => _go(ChallengeSection.streak, const DailyChallengeStreakScreen()));

  Widget? get missions {
    final m = progress?.missions;
    if (m == null || !m.enabled || m.daily.isEmpty) return null;
    return HubMissionsCard(missions: m, done: today.completed, touched: chestTouched, onTap: () => _go(ChallengeSection.missions, const DailyChallengeMissionsScreen()));
  }

  Widget? get tiles => progress == null || HubTiles.empty(progress!)
      ? null
      : HubTiles(
          progress: progress!,
          onLeague: () => _go(ChallengeSection.league, const DailyChallengeLeagueScreen()),
          onBadges: () => _go(ChallengeSection.badges, const DailyChallengeBadgesScreen()),
          onGroup: () => _go(ChallengeSection.groups, const DailyChallengeGroupsScreen()),
        );

  Widget get points => HubPointsCard(
        stats: stats,
        onRanking: today.settings.rankingVisible ? () => _go(ChallengeSection.ranking, const DailyChallengeRankingScreen()) : null,
      );

  Widget? get competition {
    final c = progress?.competition;
    return c == null ? null : CompetitionHubCard(competition: c, onTap: () => _open(DailyChallengeCompetitionScreen(competitionId: c.id)));
  }

  Widget? get friends {
    final f = progress?.friends;
    if (f == null) return null;
    final invitation = f.featuredIsInvitation ? f.featured : null;
    return HubFriendsCard(
      progress: f,
      onTap: () => invitation != null ? _open(FriendsChallengeScreen(challengeId: invitation.id)) : _go(ChallengeSection.friends, const FriendsHomeScreen()),
    );
  }
}
