import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/word_search_ranking.dart';
import '../../../providers/word_search_ranking_provider.dart';
import '../../daily_challenge/adaptive/challenge_breakpoints.dart';
import '../ws_card.dart';
import 'ws_rank_card.dart';
import 'ws_rank_filters.dart';
import 'ws_rank_play_button.dart';
import 'ws_rank_podium.dart';
import 'ws_rank_zone.dart';

/// Tablets in landscape and computers: filters on top, then the member's place
/// and the podium on the left and the players around them on the right.
class WsRankingWide extends StatelessWidget {
  final WordSearchRankingProvider provider;

  const WsRankingWide({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final board = provider.board!;
    final cs = Theme.of(context).colorScheme;
    final everyone = board.scope == WordSearchRankScope.all;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: ChallengeBreakpoints.split),
        child: ListView(padding: const EdgeInsets.fromLTRB(32, 12, 32, 32), children: [
          Row(children: [
            const Spacer(),
            SizedBox(width: 300, child: WsRankPeriodTabs(provider: provider)),
            const SizedBox(width: 16),
            WsRankScopeChips(provider: provider),
          ]),
          const SizedBox(height: 24),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              flex: 4,
              child: Column(children: [
                WsRankCard(board: board, motion: provider.motion, motionId: provider.motionId),
                const SizedBox(height: 16),
                WsCard(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: WsRankPodium(podium: board.podium, large: true, showChurch: everyone),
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
                      Expanded(child: Text(context.tr('CERCA DE TI'), style: _label(cs))),
                      Text(context.tr('ESTRELLAS'), style: _label(cs)),
                    ]),
                  ),
                  WsRankZone(provider: provider),
                  const SizedBox(height: 12),
                  WsRankPlayButton(provider: provider, primary: true),
                ]),
              ),
            ),
          ]),
        ]),
      ),
    );
  }

  static TextStyle _label(ColorScheme cs) =>
      TextStyle(fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.6, color: cs.onSurfaceVariant);
}
