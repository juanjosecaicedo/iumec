import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/daily_challenge_extras_provider.dart';
import '../../word_search/ws_card.dart';
import '../adaptive/challenge_breakpoints.dart';
import 'challenge_rank_card.dart';
import 'challenge_rank_play_button.dart';
import 'challenge_rank_podium.dart';
import 'challenge_rank_scope.dart';
import 'challenge_rank_tabs.dart';
import 'challenge_rank_zone.dart';

/// Tablets in landscape and computers: period and who is compared on top,
/// then the member's place and the podium on the left and the members around
/// them on the right.
class ChallengeRankingWide extends StatelessWidget {
  final DailyChallengeExtrasProvider provider;

  const ChallengeRankingWide({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final ranking = provider.ranking!;
    final cs = Theme.of(context).colorScheme;
    final label = TextStyle(fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.6, color: cs.onSurfaceVariant);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: ChallengeBreakpoints.split),
        child: ListView(padding: const EdgeInsets.fromLTRB(32, 12, 32, 32), children: [
          Row(children: [
            Expanded(child: ChallengeRankScope(ranking: ranking)),
            const SizedBox(width: 16),
            SizedBox(width: 340, child: ChallengeRankTabs(provider: provider)),
          ]),
          const SizedBox(height: 24),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              flex: 4,
              child: Column(children: [
                ChallengeRankCard(ranking: ranking, motion: provider.rankMotion, motionId: provider.rankMotionId),
                const SizedBox(height: 16),
                WsCard(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: ChallengeRankPodium(podium: ranking.podium, large: true),
                ),
              ]),
            ),
            const SizedBox(width: 24),
            Expanded(
              flex: 6,
              child: WsCard(
                padding: const EdgeInsets.all(12),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                    child: Row(children: [
                      Expanded(child: Text(context.tr('CERCA DE TI'), style: label)),
                      Text(context.tr('PUNTOS'), style: label),
                    ]),
                  ),
                  ChallengeRankZone(provider: provider),
                  const SizedBox(height: 12),
                  ChallengeRankPlayButton(provider: provider),
                ]),
              ),
            ),
          ]),
        ]),
      ),
    );
  }
}
