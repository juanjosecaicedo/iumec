import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/word_search_ranking.dart';
import '../../../providers/word_search_rank_motion.dart';
import '../ws_card.dart';
import 'ws_rank_odometer.dart';
import 'ws_rank_timeline.dart';
import '../ws_star_text.dart';

/// Tablets and computers: the member's place in big numbers, how many places
/// they moved and out of how many players.
class WsRankCard extends StatelessWidget {
  final WordSearchLeaderboard board;
  final WordSearchRankMotion? motion;
  final int motionId;

  const WsRankCard({super.key, required this.board, required this.motion, required this.motionId});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final rank = board.me.rank;
    final m = motion;
    final scope = board.scope == WordSearchRankScope.all ? 'TODAS LAS SEDES' : 'MI SEDE';
    final of = context.tr('★ {stars} de {n} jugadores').replaceAll('{stars}', '${board.me.stars}').replaceAll('{n}', '${board.players}');
    return WsCard(
      padding: const EdgeInsets.all(24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${context.tr('TU POSICIÓN')} · ${context.tr(scope)}',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.6, color: cs.onSurfaceVariant)),
        const SizedBox(height: 10),
        if (rank == null)
          Text(
            context.tr(board.hidden ? 'No apareces en las posiciones' : 'Juega un nivel para entrar a la tabla'),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          )
        else
          Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 16, runSpacing: 8, children: [
            WsRankOdometer(from: m?.fromRank, to: rank, motionId: motionId),
            if (m != null && m.places > 0)
              WsRankTimeline(
                motionId: motionId,
                play: true,
                builder: (context, t) => Opacity(opacity: WsRankTimeline.reveal(t), child: _Moved(motion: m)),
              ),
          ]),
        const SizedBox(height: 10),
        WsStarText(
          m != null && m.places > 0 ? '${context.tr('Antes eras #{n}').replaceAll('{n}', '${m.fromRank}')} · $of' : of,
          style: TextStyle(fontSize: 14, color: cs.onSurfaceVariant),
        ),
      ]),
    );
  }
}

class _Moved extends StatelessWidget {
  final WordSearchRankMotion motion;

  const _Moved({required this.motion});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final up = motion.rose;
    final label = (motion.places == 1 ? context.tr('1 puesto') : context.tr('{n} puestos')).replaceAll('{n}', '${motion.places}');
    return Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(color: up ? cs.primaryContainer : cs.surfaceContainer, borderRadius: BorderRadius.circular(999)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(up ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded, size: 14, color: up ? cs.primary : cs.onSurfaceVariant),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: up ? cs.primary : cs.onSurfaceVariant)),
      ]),
    );
  }
}
