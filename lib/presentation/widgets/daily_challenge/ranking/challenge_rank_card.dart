import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_challenge_ranking.dart';
import '../../../providers/daily_challenge_rank_motion.dart';
import '../../word_search/ranking/ws_rank_odometer.dart';
import '../../word_search/ranking/ws_rank_timeline.dart';
import '../../word_search/ws_card.dart';
import 'challenge_rank_format.dart';

/// Tablets and computers: the member's place in big numbers, how many places
/// they moved and out of how many members.
class ChallengeRankCard extends StatelessWidget {
  final DailyChallengeRanking ranking;
  final ChallengeRankMotion? motion;
  final int motionId;

  const ChallengeRankCard({super.key, required this.ranking, required this.motion, required this.motionId});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final mine = ranking.hidden ? null : ranking.mine;
    final m = motion;
    final scope = ranking.isNetwork ? context.tr('TODA LA RED') : (ranking.churchName ?? context.tr('Mi iglesia')).toUpperCase();
    final of = context
        .tr('{points} pts de {n} participantes')
        .replaceAll('{points}', challengeRankPoints(mine?.points ?? 0))
        .replaceAll('{n}', challengeRankPoints(ranking.players));
    return WsCard(
      padding: const EdgeInsets.all(24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${context.tr('TU POSICIÓN')} · $scope',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.6, color: cs.onSurfaceVariant)),
        const SizedBox(height: 10),
        if (mine == null)
          Text(
            context.tr(ranking.hidden ? 'No apareces en el ranking' : 'Responde el reto de hoy para entrar al ranking'),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          )
        else
          Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 16, runSpacing: 8, children: [
            WsRankOdometer(from: m?.fromRank, to: mine.rank, motionId: motionId),
            if (m != null && m.places > 0)
              WsRankTimeline(
                motionId: motionId,
                play: true,
                builder: (context, t) => Opacity(opacity: WsRankTimeline.reveal(t), child: _Moved(motion: m)),
              ),
          ]),
        const SizedBox(height: 10),
        Text(
          m != null && m.places > 0 ? '${context.tr('Antes eras #{n}').replaceAll('{n}', '${m.fromRank}')} · $of' : of,
          style: TextStyle(fontSize: 14, color: cs.onSurfaceVariant),
        ),
      ]),
    );
  }
}

class _Moved extends StatelessWidget {
  final ChallengeRankMotion motion;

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
