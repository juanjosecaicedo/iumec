import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import 'rank_models.dart';
import 'rank_row.dart';
import 'rank_show.dart';
import 'rank_skin.dart';

/// The members around the member. While the show runs, the member's row
/// counts the points won, lifts a little and trades places with the rows it
/// passes; it is painted last, over the others.
class RankRows extends StatelessWidget {
  final List<RankEntry> rows;
  final RankShow show;
  final RankSkin skin;

  const RankRows({super.key, required this.rows, required this.show, required this.skin});

  static const double rowHeight = 56;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) return const SizedBox.shrink();
    final ordered = [...rows.where((r) => !r.isMe), ...rows.where((r) => r.isMe)];
    final first = rows.first.rank;
    return SizedBox(
      height: rows.length * rowHeight,
      child: AnimatedBuilder(
        animation: show.clock,
        builder: (context, _) {
          final move = show.move;
          return Stack(clipBehavior: Clip.none, children: [
            for (final row in ordered)
              _placed(row, move == null ? row.rank.toDouble() : move.placeOf(row, show.walked), first, move),
          ]);
        },
      ),
    );
  }

  Widget _placed(RankEntry row, double place, int first, RankMove? move) {
    final gained = row.isMe ? move?.gained ?? 0 : 0;
    return Positioned(
      key: ValueKey((row.rank, row.name)),
      left: 0,
      right: 0,
      top: (place - first) * rowHeight,
      height: rowHeight - 3,
      child: AnimatedScale(
        scale: row.isMe && show.lifted ? 1.03 : 1,
        duration: const Duration(milliseconds: 200),
        child: RankRow(
          entry: row,
          place: place.round(),
          value: row.value - (gained * (1 - show.gained)).round(),
          skin: skin,
          // The same member keeps the same color wherever they are.
          tone: LuminaFaithDesignSystem.wordTone(row.name.codeUnits.fold(0, (sum, c) => sum + c)),
        ),
      ),
    );
  }
}
