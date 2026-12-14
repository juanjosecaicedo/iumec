import 'package:material_ui/material_ui.dart';
import '../../../../domain/entities/daily_challenge_ranking.dart';
import '../../../providers/daily_challenge_rank_motion.dart';
import '../../word_search/ranking/ws_rank_timeline.dart';
import 'challenge_rank_row.dart';

/// The members around the member. When their place changed, the rows start
/// where they were and slide to the new order: the member's row passes over
/// the others (it is painted last) and the points won pop in at the end. A
/// jump of more than three places does not slide: the place number rolls.
class ChallengeRankList extends StatelessWidget {
  final List<DailyChallengeRankingEntry> rows;
  final ChallengeRankMotion? motion;
  final int motionId;

  /// Put on the member's row, so the screen can scroll to it.
  final GlobalKey? meKey;

  const ChallengeRankList({super.key, required this.rows, required this.motion, required this.motionId, this.meKey});

  static const double rowHeight = 60;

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
            height: rows.length * rowHeight,
            child: Stack(children: [
              for (final row in ordered)
                Positioned(
                  key: row.isMe ? meKey : null,
                  left: 0,
                  right: 0,
                  top: (row.rank - first) * rowHeight,
                  height: rowHeight,
                  child: Transform.translate(
                    offset: Offset(0, slides ? (m!.fromRankOf(row) - row.rank) * rowHeight * (1 - slide) : 0),
                    child: ChallengeRankRow(
                      entry: row,
                      height: rowHeight,
                      gain: row.isMe ? (m?.pointsGained ?? 0) : 0,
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
