import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/game_audio/game_sound.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge_league.dart';
import '../../games/game_feel.dart';
import '../../games/stage/game_fit.dart';
import 'league_trail.dart';

/// The trail of divisions and the name of the member's, or of the one they
/// touch.
class LeagueScene extends StatefulWidget {
  final ChallengeLeague league;
  final bool wide;

  const LeagueScene({super.key, required this.league, required this.wide});

  @override
  State<LeagueScene> createState() => _LeagueSceneState();
}

class _LeagueSceneState extends State<LeagueScene> {
  int? _picked;

  void _pick(int level) {
    GameFeel.solo(level > widget.league.division ? GameSound.lock : GameSound.star, step: 1);
    setState(() => _picked = level);
  }

  String _detail(BuildContext context, int level) {
    final league = widget.league;
    final ahead = level - league.division;
    if (ahead < 0) return context.tr('Ya pasaste por aquí');
    if (ahead > 0) return context.tr(ahead == 1 ? 'Te falta 1 división' : 'Te faltan {n} divisiones').replaceAll('{n}', '$ahead');
    final place = context.tr('División {n} de {total}').replaceAll('{n}', '$level').replaceAll('{total}', '${league.divisions.length}');
    // It closes at midnight: the day that ends then is the last one to play.
    final last = league.endsAt?.subtract(const Duration(seconds: 1));
    if (last == null) return place;
    final closes = DateUtils.isSameDay(last, DateTime.now())
        ? context.tr('cierra hoy a medianoche')
        : context.tr('cierra el {day}').replaceAll('{day}', DateFormat.EEEE(Localizations.localeOf(context).languageCode).format(last));
    return '$place · $closes';
  }

  @override
  Widget build(BuildContext context) {
    final league = widget.league;
    final wide = widget.wide;
    final level = _picked ?? league.division;
    final width = wide ? 500.0 : 374.0;
    final name = level > 0 && level <= league.divisions.length ? league.divisions[level - 1] : league.divisionName;

    return GameFit(
      width: width,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        if (league.divisions.isNotEmpty)
          LeagueTrail(divisions: league.divisions, current: league.division, width: width, scale: wide ? 1.3 : 1, onPick: _pick),
        SizedBox(height: wide ? 30 : 8),
        Semantics(
          liveRegion: true,
          child: Column(children: [
            Text(
              context.tr('Liga {name}').replaceAll('{name}', name),
              textAlign: TextAlign.center,
              style: GamePalette.title(wide ? 40 : 28, height: 1.15, color: Colors.white),
            ),
            Text(
              _detail(context, level),
              textAlign: TextAlign.center,
              style: GamePalette.text(wide ? 17 : 14, weight: FontWeight.w600, color: Colors.white),
            ),
          ]),
        ),
      ]),
    );
  }
}
