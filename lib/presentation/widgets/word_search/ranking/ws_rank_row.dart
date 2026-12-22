import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/word_search_ranking.dart';
import '../ws_star_text.dart';
import '../../member_avatar/member_avatar_view.dart';

/// One player in the list: place, initials, name (and church when every
/// church is compared) and stars. The member's own row is the green one and
/// can show the stars just won ([gain], scaled in by [gainScale]).
class WsRankRow extends StatelessWidget {
  final WordSearchRankEntry entry;
  final double height;
  final bool showChurch;
  final int gain;
  final double gainScale;

  const WsRankRow({super.key, required this.entry, required this.height, this.showChurch = false, this.gain = 0, this.gainScale = 1});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final me = entry.isMe;
    final ink = me ? cs.primary : cs.onSurface;
    final church = showChurch ? entry.church : null;
    return Semantics(
      label: '${context.tr('Puesto')} ${entry.rank}, ${me ? context.tr('Tú') : entry.name}, ${entry.stars} ★',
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
            name: entry.name,
            initials: entry.initials,
            url: entry.avatarUrl,
            size: 32,
            background: cs.surfaceContainer,
            foreground: cs.onSurface,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                me ? context.tr('Tú') : entry.name,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 15, fontWeight: me ? FontWeight.w700 : FontWeight.w500, color: ink),
              ),
              if (church != null)
                Text(church, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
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
          SizedBox(
            width: 56,
            child: WsStarText('★ ${entry.stars}', textAlign: TextAlign.right, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          ),
        ]),
      ),
    );
  }
}
