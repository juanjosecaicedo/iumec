import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/word_search_ranking.dart';
import '../../../providers/word_search_ranking_provider.dart';
import 'ws_rank_focus.dart';
import 'ws_rank_hidden_note.dart';
import 'ws_rank_list.dart';

/// Up to 20 players around the member, scrolled to them; when the member is
/// hidden or has no stars yet, why they are not in it, above the list.
class WsRankZone extends StatelessWidget {
  final WordSearchRankingProvider provider;

  const WsRankZone({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final board = provider.board!;
    final cs = Theme.of(context).colorScheme;
    final list = WsRankFocus(
      focusId: (board.period, board.scope, provider.motionId, board.me.rank),
      builder: (meKey) => WsRankList(
        rows: board.around,
        motion: provider.motion,
        motionId: provider.motionId,
        showChurch: board.scope == WordSearchRankScope.all,
        meKey: meKey,
      ),
    );
    if (board.me.rank != null && !board.hidden) return list;

    // Hidden, or no stars yet: why the member is not in the list, then the list itself.
    final week = board.period == WordSearchRankPeriod.week;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (board.hidden)
        WsRankHiddenNote(provider: provider)
      else
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 8),
          child: Column(children: [
            Icon(Icons.emoji_events_outlined, size: 32, color: cs.onSurfaceVariant),
            const SizedBox(height: 8),
            Text(context.tr('Juega un nivel para entrar a la tabla'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(
              context.tr(week ? 'Cada estrella que ganes esta semana te sube de puesto.' : 'Cada estrella que ganes te sube de puesto.'),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: cs.onSurfaceVariant),
            ),
          ]),
        ),
      if (board.around.isNotEmpty) list,
    ]);
  }
}
