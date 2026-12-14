import 'package:material_ui/material_ui.dart';
import '../../../providers/daily_challenge_extras_provider.dart';
import '../adaptive/challenge_breakpoints.dart';
import 'challenge_rank_banner.dart';
import 'challenge_rank_play_button.dart';
import 'challenge_rank_podium.dart';
import 'challenge_rank_scope.dart';
import 'challenge_rank_tabs.dart';
import 'challenge_rank_zone.dart';

/// Phones and tablets in portrait: period, who is compared, podium, what
/// changed and the members around the member, with the button pinned below.
class ChallengeRankingCompact extends StatelessWidget {
  final DailyChallengeExtrasProvider provider;

  const ChallengeRankingCompact({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final ranking = provider.ranking!;
    final cs = Theme.of(context).colorScheme;
    return Column(children: [
      Expanded(
        child: ChallengeReadable(
          maxWidth: 640,
          child: RefreshIndicator(
            onRefresh: () => provider.loadRanking(),
            child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 16), children: [
              ChallengeRankTabs(provider: provider),
              const SizedBox(height: 8),
              ChallengeRankScope(ranking: ranking),
              const SizedBox(height: 14),
              ChallengeRankPodium(podium: ranking.podium),
              ChallengeRankBanner(motion: provider.rankMotion, motionId: provider.rankMotionId),
              const SizedBox(height: 10),
              ChallengeRankZone(provider: provider),
            ]),
          ),
        ),
      ),
      DecoratedBox(
        decoration: BoxDecoration(border: Border(top: BorderSide(color: cs.outlineVariant))),
        child: SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(16, 10, 16, 16),
          child: ChallengeReadable(maxWidth: 640, child: ChallengeRankPlayButton(provider: provider)),
        ),
      ),
    ]);
  }
}
