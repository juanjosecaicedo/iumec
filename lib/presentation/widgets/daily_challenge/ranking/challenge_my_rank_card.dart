import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge_ranking.dart';

/// The member's own place on top of the ranking, with the points they need to
/// reach the place ahead.
class ChallengeMyRankCard extends StatelessWidget {
  final DailyChallengeRankingEntry me;
  final List<DailyChallengeRankingEntry> entries;

  const ChallengeMyRankCard({super.key, required this.me, required this.entries});

  String _hint(BuildContext context) {
    if (me.rank <= 1) return context.tr('¡Vas en el primer lugar!');
    final ahead = entries.where((e) => e.rank == me.rank - 1).firstOrNull;
    if (ahead == null) return context.tr('Sigue sumando para subir de puesto.');
    final gap = ahead.points > me.points ? ahead.points - me.points : 0;
    return context.tr('A {p} pts del puesto #{r}').replaceAll('{p}', '$gap').replaceAll('{r}', '${ahead.rank}');
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: cs.primaryContainer,
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
        border: Border.all(color: cs.primary, width: 2),
      ),
      child: Row(children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48),
          child: Text('#${me.rank}', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: cs.primary)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
              '${context.tr('Tú')} · ${me.displayName}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              overflow: TextOverflow.ellipsis,
            ),
            Text(_hint(context), style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
          ]),
        ),
        Text('${me.points}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
      ]),
    );
  }
}
