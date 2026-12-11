import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge_league.dart';
import 'challenge_league_emblem.dart';

/// The member's division: its emblem large, "División 4 de 6", "Liga Olivo"
/// and how the week works, on the division's own light tone.
class ChallengeLeagueHeader extends StatelessWidget {
  final ChallengeLeague league;

  const ChallengeLeagueHeader({super.key, required this.league});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tone = LuminaFaithDesignSystem.leagueTone(league.division);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final text = league.joined
        ? context.tr('Los {n} primeros suben de división. La liga cierra el domingo a la medianoche.').replaceAll('{n}', '${league.promote}')
        : context.tr('Responde el reto de hoy para entrar a tu liga de esta semana.');

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        // The division's tone is light; on dark mode the card stays neutral.
        color: dark ? cs.surfaceContainer : tone.soft,
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Row(children: [
        ChallengeLeagueEmblem(level: league.division, size: 84, state: LeagueEmblemState.current),
        const SizedBox(width: 16),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
              context.tr('División {n} de {total}').replaceAll('{n}', '${league.division}').replaceAll('{total}', '${league.divisions.length}'),
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0.4, color: dark ? cs.onSurfaceVariant : tone.ink),
            ),
            Text(context.tr('Liga {name}').replaceAll('{name}', league.divisionName), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(text, style: TextStyle(fontSize: 13, height: 1.35, color: cs.onSurfaceVariant)),
          ]),
        ),
      ]),
    );
  }
}
