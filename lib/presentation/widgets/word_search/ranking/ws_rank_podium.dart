import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/word_search_ranking.dart';
import '../ws_star_text.dart';
import '../../member_avatar/member_avatar_view.dart';

/// The first three places in gold, silver and bronze, second on the left and
/// third on the right, each on a step as tall as its place deserves.
class WsRankPodium extends StatelessWidget {
  final List<WordSearchRankEntry> podium;
  final bool large;
  final bool showChurch;

  const WsRankPodium({super.key, required this.podium, this.large = false, this.showChurch = false});

  @override
  Widget build(BuildContext context) {
    WordSearchRankEntry? at(int rank) => podium.where((e) => e.rank == rank).firstOrNull;
    final steps = large ? const [64.0, 88.0, 48.0] : const [56.0, 76.0, 40.0];
    return Semantics(
      label: context.tr('Podio'),
      child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        for (final (i, rank) in const [2, 1, 3].indexed) ...[
          if (i > 0) SizedBox(width: large ? 10 : 8),
          Expanded(child: _Step(entry: at(rank), rank: rank, step: steps[i], large: large, showChurch: showChurch)),
        ],
      ]),
    );
  }
}

class _Step extends StatelessWidget {
  final WordSearchRankEntry? entry;
  final int rank;
  final double step;
  final bool large;
  final bool showChurch;

  const _Step({required this.entry, required this.rank, required this.step, required this.large, required this.showChurch});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tone = LuminaFaithDesignSystem.medalTone(context, rank)!;
    final e = entry;
    final avatar = (rank == 1 ? 56.0 : 48.0) + (large ? 4 : 0);
    final caption = [if (showChurch && e?.church != null) e!.church!, '★ ${e?.stars ?? 0}'].join(' · ');
    return Column(mainAxisSize: MainAxisSize.min, children: [
      if (e != null) ...[
        Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: tone.ring, width: 2)),
          child: MemberAvatarView(
            name: e.name,
            initials: e.initials,
            url: e.avatarUrl,
            size: avatar - 8,
            background: tone.soft,
            foreground: tone.ink,
          ),
        ),
        const SizedBox(height: 4),
        Text(e.isMe ? context.tr('Tú') : e.name, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: large ? 14 : 13, fontWeight: FontWeight.w600)),
        WsStarText(caption, maxLines: 1, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
        const SizedBox(height: 4),
      ],
      Container(
        height: step,
        width: double.infinity,
        alignment: Alignment.topCenter,
        padding: const EdgeInsets.only(top: 8),
        decoration: BoxDecoration(
          color: e == null ? cs.surfaceContainer : tone.soft,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
        ),
        child: Text('$rank', style: TextStyle(fontSize: large ? 22 : 20, fontWeight: FontWeight.w800, color: e == null ? cs.onSurfaceVariant : tone.ink)),
      ),
    ]);
  }
}
