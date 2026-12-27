import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/word_search_ranking.dart';
import '../../../providers/word_search_ranking_provider.dart';
import 'ws_rank_hidden_note.dart';

/// Above the list, why the member is not in it: they hide from the ranking,
/// or have no stars yet.
class WsRankNote extends StatelessWidget {
  final WordSearchRankingProvider provider;
  final WordSearchLeaderboard board;

  const WsRankNote({super.key, required this.provider, required this.board});

  @override
  Widget build(BuildContext context) {
    if (board.hidden) return WsRankHiddenNote(provider: provider);
    final c = GamePalette.of(context);
    final week = board.period == WordSearchRankPeriod.week;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 20),
      child: Column(children: [
        Icon(Icons.emoji_events_outlined, size: 32, color: c.muted),
        const SizedBox(height: 8),
        Text(
          context.tr('Juega un nivel para entrar a la tabla'),
          textAlign: TextAlign.center,
          style: GamePalette.text(16, weight: FontWeight.w700, color: c.ink),
        ),
        const SizedBox(height: 4),
        Text(
          context.tr(week ? 'Cada estrella que ganes esta semana te sube de puesto.' : 'Cada estrella que ganes te sube de puesto.'),
          textAlign: TextAlign.center,
          style: GamePalette.text(14, color: c.muted),
        ),
      ]),
    );
  }
}
