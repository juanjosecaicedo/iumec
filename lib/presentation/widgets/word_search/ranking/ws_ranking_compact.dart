import 'package:material_ui/material_ui.dart';
import '../../daily_challenge/adaptive/challenge_breakpoints.dart';
import '../../../providers/word_search_ranking_provider.dart';
import '../../../../domain/entities/word_search_ranking.dart';
import 'ws_rank_banner.dart';
import 'ws_rank_filters.dart';
import 'ws_rank_play_button.dart';
import 'ws_rank_podium.dart';
import 'ws_rank_zone.dart';

/// Phones and tablets in portrait: filters, podium, what changed and the
/// players around the member, with the play button pinned at the bottom.
class WsRankingCompact extends StatelessWidget {
  final WordSearchRankingProvider provider;

  const WsRankingCompact({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final board = provider.board!;
    final cs = Theme.of(context).colorScheme;
    return Column(children: [
      Expanded(
        child: ChallengeReadable(
          maxWidth: 640,
          child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 16), children: [
            WsRankPeriodTabs(provider: provider),
            const SizedBox(height: 8),
            WsRankScopeChips(provider: provider, showReset: true),
            const SizedBox(height: 14),
            WsRankPodium(podium: board.podium, showChurch: board.scope == WordSearchRankScope.all),
            const SizedBox(height: 12),
            WsRankBanner(motion: provider.motion, motionId: provider.motionId),
            const SizedBox(height: 10),
            WsRankZone(provider: provider),
          ]),
        ),
      ),
      DecoratedBox(
        decoration: BoxDecoration(border: Border(top: BorderSide(color: cs.outlineVariant))),
        child: SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(16, 10, 16, 16),
          child: ChallengeReadable(maxWidth: 640, child: WsRankPlayButton(provider: provider)),
        ),
      ),
    ]);
  }
}
