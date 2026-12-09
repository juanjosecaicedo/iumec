import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';
import '../ranking/challenge_rank_badge.dart';
import '../ranking/challenge_trophy.dart';

/// A place in a friend challenge (team or player): colored badge, tinted card,
/// a trophy for the first and the score on the right.
class FriendRankRow extends StatelessWidget {
  final int rank;
  final String name;
  final String subtitle;
  final String value;
  final String? valueNote;
  final Widget? leading;
  final bool dimmed;

  const FriendRankRow({
    super.key,
    required this.rank,
    required this.name,
    required this.subtitle,
    required this.value,
    this.valueNote,
    this.leading,
    this.dimmed = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tone = dimmed ? null : LuminaFaithDesignSystem.rankTone(context, rank);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(children: [
        ChallengeRankBadge(rank: rank),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.fromLTRB(12, 8, 14, 8),
            decoration: BoxDecoration(
              color: tone?.soft ?? cs.surface,
              borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusMd),
              border: Border.all(color: tone?.line ?? cs.outlineVariant, width: tone == null ? 1 : 1.5),
            ),
            child: Row(children: [
              if (leading != null) ...[leading!, const SizedBox(width: 10)],
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Flexible(child: Text(name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis)),
                    if (rank == 1 && !dimmed) ...[const SizedBox(width: 6), const ChallengeTrophy()],
                  ]),
                  Text(subtitle, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                ]),
              ),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(value, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: tone?.ink ?? cs.onSurface)),
                if (valueNote != null) Text(valueNote!, style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
              ]),
            ]),
          ),
        ),
      ]),
    );
  }
}
