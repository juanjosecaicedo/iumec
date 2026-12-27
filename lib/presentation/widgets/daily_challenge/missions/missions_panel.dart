import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge_progress.dart';
import '../../games/stage/game_panel_title.dart';
import 'mission_row.dart';

/// Today's and this week's missions, and how long each has left.
class MissionsPanel extends StatelessWidget {
  final ChallengeMissions missions;

  const MissionsPanel({super.key, required this.missions});

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    final now = DateTime.now();
    final hours = 24 - now.hour;
    final days = DateTime.sunday - now.weekday;
    final daily = context.tr(hours == 1 ? 'Se renuevan en 1 h' : 'Se renuevan en {n} h').replaceAll('{n}', '$hours');
    final weekly = context.tr(days == 0 ? 'Cierra hoy' : days == 1 ? 'Cierra mañana' : 'Cierra en {n} días').replaceAll('{n}', '$days');

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (missions.daily.isEmpty && missions.weekly.isEmpty)
        Padding(
          padding: const EdgeInsets.all(32),
          child: Text(context.tr('Hoy no hay misiones.'), textAlign: TextAlign.center, style: GamePalette.text(15, color: c.muted)),
        ),
      if (missions.daily.isNotEmpty) ...[
        GamePanelTitle(context.tr('Hoy'), note: daily),
        for (final m in missions.daily) Padding(padding: const EdgeInsets.only(top: 12), child: MissionRow(mission: m)),
        const SizedBox(height: 28),
      ],
      if (missions.weekly.isNotEmpty) ...[
        GamePanelTitle(context.tr('Misión de la semana'), note: weekly),
        for (final m in missions.weekly) Padding(padding: const EdgeInsets.only(top: 12), child: MissionRow(mission: m)),
        const SizedBox(height: 18),
      ],
      Text(
        context.tr('Los puntos de las misiones suman a tu liga y al ranking.'),
        style: GamePalette.text(13, height: 19 / 13, color: c.muted),
      ),
    ]);
  }
}
