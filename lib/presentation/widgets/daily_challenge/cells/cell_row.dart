import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge_groups.dart';
import '../../games/stage/game_bar.dart';
import '../friends/friend_labels.dart';

/// A cell of the competition with its bar, as a share of the best one.
class CellRow extends StatelessWidget {
  final ChallengeGroupStanding cell;
  final double best;

  const CellRow({super.key, required this.cell, required this.best});

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    final mine = cell.isMine;
    final ink = mine ? Colors.white : c.ink;
    final bold = GamePalette.text(16, weight: FontWeight.w700, color: ink);
    final detail = context
        .tr('{n} miembros · {done} respondieron hoy')
        .replaceAll('{n}', '${cell.membersCount}')
        .replaceAll('{done}', '${cell.answeredToday}');

    return MergeSemantics(
      child: Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(color: mine ? GamePalette.cell : c.soft, borderRadius: BorderRadius.circular(18)),
        child: Row(children: [
          SizedBox(width: 26, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text('${cell.rank}', style: bold))),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(cell.name, style: bold)),
                const SizedBox(width: 8),
                Text(FriendLabels.points(cell.score), style: bold),
              ]),
              const SizedBox(height: 6),
              GameBar(
                value: best <= 0 ? 0 : cell.score / best,
                color: mine ? GamePalette.goldLight : GamePalette.cellBar,
                track: mine ? GamePalette.cellDeep : c.line,
              ),
              const SizedBox(height: 5),
              Text(detail, style: GamePalette.text(13, color: mine ? Colors.white : c.muted)),
            ]),
          ),
        ]),
      ),
    );
  }
}
