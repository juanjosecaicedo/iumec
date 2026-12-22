import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_challenge_ranking.dart';
import 'challenge_rank_format.dart';
import '../../member_avatar/member_avatar_view.dart';

/// One member in the list: place, initials, name with their church (network)
/// or streak, and points. The member's own row is the green one and can show
/// the points just won ([gain], scaled in by [gainScale]).
class ChallengeRankRow extends StatelessWidget {
  final DailyChallengeRankingEntry entry;
  final double height;
  final int gain;
  final double gainScale;

  const ChallengeRankRow({super.key, required this.entry, required this.height, this.gain = 0, this.gainScale = 1});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final me = entry.isMe;
    final name = me ? context.tr('Tú') : entry.displayName;
    return Semantics(
      label: '${context.tr('Puesto')} ${entry.rank}, $name, ${entry.points} ${context.tr('pts')}',
      excludeSemantics: true,
      child: Container(
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: me ? cs.primaryContainer : cs.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: me ? cs.primary : Colors.transparent),
        ),
        child: Row(children: [
          SizedBox(
            width: 44,
            child: Text('#${entry.rank}', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: me ? cs.primary : cs.onSurfaceVariant)),
          ),
          MemberAvatarView(
            name: entry.displayName,
            initials: entry.initials,
            url: entry.avatarUrl,
            size: 32,
            background: cs.surfaceContainer,
            foreground: cs.onSurface,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(name, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 15, fontWeight: me ? FontWeight.w700 : FontWeight.w500, color: me ? cs.primary : cs.onSurface)),
              Text(challengeRankDetail(context, entry), maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
            ]),
          ),
          if (gain > 0)
            Transform.scale(
              scale: gainScale,
              child: Opacity(
                opacity: gainScale.clamp(0, 1).toDouble(),
                child: Text('+$gain', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: cs.primary)),
              ),
            ),
          const SizedBox(width: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 56),
            child: Text(challengeRankPoints(entry.points), textAlign: TextAlign.right, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          ),
        ]),
      ),
    );
  }
}
