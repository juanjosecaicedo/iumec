import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge_groups.dart';
import '../../games/stage/game_figures.dart';
import '../../games/stage/game_note.dart';
import '../../games/stage/game_panel_title.dart';
import '../challenge_labels.dart';
import '../friends/friend_labels.dart';
import 'cell_row.dart';

/// The competition, the cell's figures, what it lacks to climb and the table.
class CellPanel extends StatelessWidget {
  final ChallengeGroupCompetition competition;

  const CellPanel({super.key, required this.competition});

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    final k = competition;
    final average = k.scoring == 'average';
    final finished = k.status == 'finished';
    final state = finished
        ? context.tr('Finalizada')
        : FriendLabels.t(context, k.daysLeft == 1 ? 'queda 1 día' : 'quedan {n} días', {'n': k.daysLeft});
    final wins = context.tr(average ? 'Gana la célula con mejor promedio por miembro.' : 'Gana la célula con más puntos.');
    final prize = k.prize == null ? null : FriendLabels.t(context, 'Premio: {prize}', {'prize': k.prize!});
    final behind = k.behindBy != null && k.aheadName != null
        ? FriendLabels.t(context, 'Faltan {n} puntos para alcanzar a {name}.', {'n': FriendLabels.points(k.behindBy!), 'name': k.aheadName!})
        : null;
    final best = k.standings.fold(0.0, (top, s) => s.score > top ? s.score : top);

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Semantics(header: true, child: Text(k.name, style: GamePalette.title(20, color: c.ink))),
      Text('${ChallengeLabels.span(context, k.startsOn, k.endsOn)} · $state. $wins', style: GamePalette.text(14, height: 20 / 14, color: c.muted)),
      const SizedBox(height: 12),
      GameFigures([
        (color: GamePalette.blue, value: FriendLabels.points(k.myGroup.score), label: context.tr(average ? 'Promedio' : 'Puntos')),
        (color: GamePalette.streakDay, value: '${k.myGroup.groupStreak} ${context.tr(k.myGroup.groupStreak == 1 ? 'día' : 'días')}', label: context.tr('Racha grupal')),
        (color: GamePalette.amber, value: '${k.myPoints}', label: context.tr('Tu aporte')),
      ]),
      if (behind != null || prize != null) ...[
        const SizedBox(height: 12),
        GameNote(behind ?? prize!, detail: behind == null ? null : prize),
      ],
      const SizedBox(height: 16),
      GamePanelTitle(context.tr('Tabla de células')),
      const SizedBox(height: 10),
      for (final cell in k.standings) CellRow(cell: cell, best: best),
    ]);
  }
}
