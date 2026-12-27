import 'package:material_ui/material_ui.dart';
import 'rank_banner.dart';
import 'rank_layout.dart';
import 'rank_models.dart';
import 'rank_rows.dart';
import 'rank_scroll.dart';
import 'rank_show.dart';
import 'rank_skin.dart';

/// How the panel takes its height: the rest of the screen, as much as it
/// needs (the button stays outside), or centred beside the stage.
enum RankPanelFit { fill, flow, wide }

/// Who is compared, what changed and the members around the member.
class RankPanel extends StatelessWidget {
  final RankSkin skin;
  final Object stageId;
  final RankShow show;
  final List<RankEntry> rows;
  final RankParts parts;
  final RankPanelFit fit;

  const RankPanel({super.key, required this.skin, required this.stageId, required this.show, required this.rows, required this.parts, required this.fit});

  /// Five rows, the member's in the middle.
  static const double _five = 5 * RankRows.rowHeight;

  @override
  Widget build(BuildContext context) {
    final note = parts.note;
    final list = RankRows(rows: rows, show: show, skin: skin);
    final head = [
      parts.scope,
      if (show.move != null) ...[const SizedBox(height: 12), RankBanner(show: show, words: parts.words)],
      const SizedBox(height: 12),
    ];
    final mine = rows.indexWhere((r) => r.isMe);
    final Widget body = note == null
        ? RankScroll(focusId: stageId, row: mine, child: list)
        : SingleChildScrollView(child: Column(children: [note, list]));

    return Padding(
      padding: switch (fit) {
        RankPanelFit.fill => const EdgeInsets.fromLTRB(16, 20, 16, 16),
        RankPanelFit.flow => const EdgeInsets.fromLTRB(16, 20, 16, 0),
        RankPanelFit.wide => const EdgeInsets.symmetric(horizontal: 52, vertical: 24),
      },
      child: switch (fit) {
        RankPanelFit.fill => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [...head, Expanded(child: body), const SizedBox(height: 12), parts.button]),
        RankPanelFit.flow => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [...head, ?note, list]),
        RankPanelFit.wide => ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              ...head,
              Flexible(child: ConstrainedBox(constraints: BoxConstraints(maxHeight: note == null ? _five : _five + 200), child: body)),
              const SizedBox(height: 14),
              parts.button,
            ]),
          ),
      },
    );
  }
}
