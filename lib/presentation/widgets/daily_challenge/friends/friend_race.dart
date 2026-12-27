import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/friend_challenge.dart';
import '../../games/stage/game_fit.dart';
import '../challenge_labels.dart';
import 'friend_labels.dart';
import 'friend_race_lane.dart';

/// The teams as a race: the first ones and always the member's.
class FriendRace extends StatelessWidget {
  final FriendChallengeDetail detail;
  final bool wide;

  const FriendRace({super.key, required this.detail, required this.wide});

  static const int _most = 3;

  @override
  Widget build(BuildContext context) {
    final d = detail;
    final playing = d.teams.where((t) => !t.disqualified).toList();
    final shown = playing.take(_most).toList();
    final mine = d.myTeam;
    if (mine != null && !mine.disqualified && !shown.any((t) => t.isMine)) shown[shown.length - 1] = mine;
    final best = playing.fold(0.0, (top, t) => t.score > top ? t.score : top);
    var rival = 0;

    return GameFit(
      child: Padding(
        padding: EdgeInsets.fromLTRB(12, 0, wide ? 12 : 20, 0),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(
            FriendLabels.t(context, 'Día {d} de {n} · termina el {date}',
                {'d': d.summary.dayNumber ?? 1, 'n': d.summary.days, 'date': ChallengeLabels.monthDay(context, d.summary.endsOn)}),
            style: GamePalette.text(wide ? 17 : 14, weight: FontWeight.w700, color: Colors.white),
          ),
          for (final (i, t) in shown.indexed) ...[
            SizedBox(height: wide ? 24 : 8),
            FriendRaceLane(
              label: '${t.rank}.º ${t.name}${t.isMine ? ' · ${context.tr('tu equipo')}' : ''}',
              value: FriendLabels.points(t.score),
              share: best <= 0 ? 0 : t.score / best,
              color: t.isMine ? GamePalette.gold : GamePalette.lanes[rival++ % GamePalette.lanes.length],
              track: GamePalette.cover(d.summary.cover).deep,
              delay: Duration(milliseconds: 300 + 120 * i),
              wide: wide,
            ),
          ],
        ]),
      ),
    );
  }
}
