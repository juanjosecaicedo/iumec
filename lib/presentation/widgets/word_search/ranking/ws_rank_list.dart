import 'package:material_ui/material_ui.dart';
import '../../../../domain/entities/word_search_ranking.dart';
import '../../../providers/word_search_rank_motion.dart';
import 'ws_rank_row.dart';
import 'ws_rank_timeline.dart';

/// The players around the member. When their place changed, the rows start
/// where they were and slide to the new order: the member's row passes over
/// the others (it is painted last) and the stars won pop in at the end. A
/// jump of more than three places does not slide: the place number rolls.
class WsRankList extends StatelessWidget {
  final List<WordSearchRankEntry> rows;
  final WordSearchRankMotion? motion;
  final int motionId;
  final bool showChurch;

  /// Put on the member's row, so the screen can scroll to it.
  final GlobalKey? meKey;

  const WsRankList({super.key, required this.rows, required this.motion, required this.motionId, this.showChurch = false, this.meKey});

  double get _rowHeight => showChurch ? 60 : 52;

  @override
  Widget build(BuildContext context) {
    final m = motion;
    final slides = m != null && !m.bigJump && m.places > 0;
    // Others first, the member last: their row passes over the ones it overtakes.
    final ordered = [...rows.where((r) => !r.isMe), ...rows.where((r) => r.isMe)];
    final first = rows.isEmpty ? 0 : rows.first.rank;

    return WsRankTimeline(
      motionId: motionId,
      play: m != null,
      builder: (context, t) {
        final slide = WsRankTimeline.slide(t);
        final pop = Curves.elasticOut.transform(WsRankTimeline.reveal(t));
        return ClipRect(
          child: SizedBox(
            height: rows.length * _rowHeight,
            child: Stack(children: [
              for (final row in ordered)
                Positioned(
                  key: row.isMe ? meKey : null,
                  left: 0,
                  right: 0,
                  top: (row.rank - first) * _rowHeight,
                  height: _rowHeight,
                  child: Transform.translate(
                    offset: Offset(0, slides ? (m!.fromRankOf(row) - row.rank) * _rowHeight * (1 - slide) : 0),
                    child: WsRankRow(
                      entry: row,
                      height: _rowHeight,
                      showChurch: showChurch,
                      gain: row.isMe ? (m?.starsGained ?? 0) : 0,
                      gainScale: pop,
                    ),
                  ),
                ),
            ]),
          ),
        );
      },
    );
  }
}
