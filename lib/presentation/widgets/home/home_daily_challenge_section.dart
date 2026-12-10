import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/di/injection.dart';
import '../../providers/daily_challenge_provider.dart';
import '../../providers/member_session_provider.dart';
import '../../screens/daily_challenge/daily_challenge_play.dart';
import '../../screens/daily_challenge/daily_challenge_routes.dart';
import '../../screens/daily_challenge/daily_challenge_shell_screen.dart';
import '../navigation_tab_indices.dart';
import '../daily_challenge/challenge_home_card.dart';
import '../daily_challenge/motion/challenge_fade_in.dart';

/// Shows today's challenge on the home for identified members. Hidden when the
/// module is off for their church, there are no questions today or it failed to load.
class HomeDailyChallengeSection extends StatefulWidget {
  const HomeDailyChallengeSection({super.key});

  @override
  State<HomeDailyChallengeSection> createState() => _HomeDailyChallengeSectionState();
}

class _HomeDailyChallengeSectionState extends State<HomeDailyChallengeSection> {
  int? _lastMemberId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final memberId = context.watch<MemberSessionProvider>().profile?.id;
    if (memberId != _lastMemberId) {
      _lastMemberId = memberId;
      if (memberId != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) sl<DailyChallengeProvider>().load();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_lastMemberId == null) return const SizedBox.shrink();

    return ChangeNotifierProvider<DailyChallengeProvider>.value(
      value: sl<DailyChallengeProvider>(),
      child: Consumer<DailyChallengeProvider>(
        builder: (context, provider, _) {
          final today = provider.today;
          if (today == null || !today.enabled || today.questions.isEmpty) {
            return const SizedBox.shrink();
          }
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: ChallengeFadeIn(
              child: ChallengeHomeCard(
                today: today,
                onOpen: () => NavigationShellScope.openOrPush(
                  context,
                  tabIndex: NavigationTabIndex.dailyChallenge,
                  fallback: (_) => const DailyChallengeShellScreen(),
                ),
                onAnswer: () {
                  final current = today.current;
                  if (current != null) {
                    pushDailyChallenge(context, dailyChallengePlayScreen(current));
                  }
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
