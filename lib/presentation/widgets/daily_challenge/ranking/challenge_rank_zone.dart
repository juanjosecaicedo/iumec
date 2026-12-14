import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/daily_challenge_extras_provider.dart';
import '../../word_search/ranking/ws_rank_focus.dart';
import 'challenge_rank_hidden_note.dart';
import 'challenge_rank_list.dart';

/// Up to 20 members around the member, scrolled to them; when the member is
/// hidden or has no points yet, why they are not in it, above the list.
class ChallengeRankZone extends StatelessWidget {
  final DailyChallengeExtrasProvider provider;

  const ChallengeRankZone({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final ranking = provider.ranking!;
    final cs = Theme.of(context).colorScheme;
    final list = WsRankFocus(
      focusId: (ranking.period, provider.rankMotionId, ranking.mine?.rank),
      builder: (meKey) => ChallengeRankList(
        rows: ranking.around,
        motion: provider.rankMotion,
        motionId: provider.rankMotionId,
        meKey: meKey,
      ),
    );
    if (ranking.mine != null && !ranking.hidden) return list;

    // Hidden, or no points yet: why the member is not in the list, then the list itself.
    final message = switch (ranking.period) {
      'week' => 'Cada punto que ganes esta semana te sube de puesto.',
      'month' => 'Cada punto que ganes este mes te sube de puesto.',
      _ => 'Cada punto que ganes te sube de puesto.',
    };
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (ranking.hidden)
        ChallengeRankHiddenNote(provider: provider)
      else
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 8),
          child: Column(children: [
            Icon(Icons.emoji_events_outlined, size: 32, color: cs.onSurfaceVariant),
            const SizedBox(height: 8),
            Text(
              context.tr(ranking.around.isEmpty ? 'Aún no hay puntos en este período' : 'Responde el reto de hoy para entrar al ranking'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(context.tr(message), textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: cs.onSurfaceVariant)),
          ]),
        ),
      if (ranking.around.isNotEmpty) list,
    ]);
  }
}
