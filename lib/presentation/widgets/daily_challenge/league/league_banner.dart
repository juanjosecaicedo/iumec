import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge_league.dart';
import 'challenge_league_emblem.dart';

/// Where the member stands this week: going up, staying or about to go down
/// (never in red).
class LeagueBanner extends StatelessWidget {
  final ChallengeLeague league;

  const LeagueBanner({super.key, required this.league});

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    final up = league.joined && league.zone == 'promote' && league.division < league.divisions.length;
    final next = up ? league.division + 1 : league.division;
    final (title, detail) = !league.joined
        ? ('Aún no entras', 'Responde el reto de hoy para entrar a tu liga de esta semana.')
        : up
            ? ('Vas a subir a la Liga {name}', 'Vas {r}.º y suben los {n} primeros')
            : league.zone == 'demote'
                ? ('Estás en zona de descenso', 'Vas {r}.º. Responde hoy y recupera puestos')
                : league.division == league.divisions.length
                    ? ('Estás en la división más alta', 'Vas {r}.º de {total}')
                    : ('Suma puntos para subir', 'Vas {r}.º y suben los {n} primeros');
    String fill(String text) => context
        .tr(text)
        .replaceAll('{name}', up ? league.divisions[next - 1] : league.divisionName)
        .replaceAll('{r}', '${league.rank ?? '–'}')
        .replaceAll('{n}', '${league.promote}')
        .replaceAll('{total}', '${league.total}');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(color: up ? c.rightSoft : c.soft, borderRadius: BorderRadius.circular(18)),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(5),
          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
          child: ChallengeLeagueEmblem(level: next, size: 38),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(fill(title), style: GamePalette.text(16, weight: FontWeight.w700, color: c.ink)),
            Text(fill(detail), style: GamePalette.text(13, color: c.muted)),
          ]),
        ),
      ]),
    );
  }
}
