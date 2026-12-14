import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_challenge_ranking.dart';
import 'challenge_rank_format.dart';

/// Who is compared (the whole network or the member's church, set by the
/// church, not chosen here) and when the period starts over.
class ChallengeRankScope extends StatelessWidget {
  final DailyChallengeRanking ranking;
  final bool showReset;

  const ChallengeRankScope({super.key, required this.ranking, this.showReset = true});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final label = ranking.isNetwork ? context.tr('Toda la red') : (ranking.churchName ?? context.tr('Mi iglesia'));
    final resets = showReset ? challengeRankResets(context, ranking.period) : null;
    final pill = Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(ranking.isNetwork ? LucideIcons.globe : LucideIcons.church, size: 14, color: cs.onSurfaceVariant),
        const SizedBox(width: 6),
        Flexible(
          child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: cs.onSurface)),
        ),
      ]),
    );
    if (resets == null) return Align(alignment: Alignment.centerLeft, child: pill);
    return Row(children: [
      Flexible(child: pill),
      const SizedBox(width: 12),
      Text(resets, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
    ]);
  }
}
