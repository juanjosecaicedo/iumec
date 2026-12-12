import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/word_search_ranking.dart';
import '../../../providers/word_search_ranking_provider.dart';
import 'ws_rank_hidden_note.dart';
import 'ws_rank_list.dart';

/// The list of players around the member, or why there is none yet.
class WsRankZone extends StatelessWidget {
  final WordSearchRankingProvider provider;

  const WsRankZone({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final board = provider.board!;
    final cs = Theme.of(context).colorScheme;
    if (board.hidden) return WsRankHiddenNote(provider: provider);
    if (board.me.rank == null) {
      final week = board.period == WordSearchRankPeriod.week;
      return Padding(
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
      );
    }
    return WsRankList(
      rows: board.around,
      motion: provider.motion,
      motionId: provider.motionId,
      showChurch: board.scope == WordSearchRankScope.all,
    );
  }
}
