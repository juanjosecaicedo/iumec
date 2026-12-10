import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/daily_challenge_ranking.dart';
import 'ranking/challenge_rank_badge.dart';
import 'ranking/challenge_trophy.dart';

/// One member in the ranking: the place in a colored badge and a card with the
/// name, streak (and church, in the network ranking) and points, tinted for the
/// first four places. The first one gets a trophy.
class ChallengeRankingRow extends StatelessWidget {
  final DailyChallengeRankingEntry entry;

  const ChallengeRankingRow({super.key, required this.entry});

  String get _initials {
    final parts = entry.displayName.split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tone = LuminaFaithDesignSystem.rankTone(context, entry.rank);
    final name = entry.isMe ? '${entry.displayName} (${context.tr('tú')})' : entry.displayName;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(children: [
        ChallengeRankBadge(rank: entry.rank),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.fromLTRB(10, 8, 14, 8),
            decoration: BoxDecoration(
              color: tone?.soft ?? cs.surface,
              borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusMd),
              border: Border.all(color: tone?.line ?? cs.outlineVariant, width: tone == null ? 1 : 1.5),
            ),
            child: Row(children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: tone == null ? cs.surfaceContainer : cs.surface,
                foregroundColor: tone?.ink ?? cs.onSurfaceVariant,
                child: Text(_initials, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Flexible(
                      child: Text(name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis),
                    ),
                    if (entry.rank == 1) ...[const SizedBox(width: 6), const ChallengeTrophy()],
                  ]),
                  Text(
                    [
                      '${context.tr('Racha')} ${entry.currentStreak} ${context.tr('días')}',
                      if (entry.churchName != null) entry.churchName!,
                    ].join(' · '),
                    style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                    overflow: TextOverflow.ellipsis,
                  ),
                ]),
              ),
              Text(
                '${entry.points}',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: tone?.ink ?? cs.onSurface),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}
