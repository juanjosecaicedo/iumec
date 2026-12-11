import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_challenge_competition.dart';
import '../../../providers/daily_challenge_competition_provider.dart';
import '../../../widgets/daily_challenge/competition/competition_labels.dart';
import '../../../widgets/daily_challenge/competition/competition_my_unit_card.dart';
import '../../../widgets/daily_challenge/competition/competition_representatives_list.dart';
import '../../../widgets/daily_challenge/competition/competition_standings_list.dart';
import '../../../widgets/daily_challenge/adaptive/challenge_breakpoints.dart';

/// Standings of the competition, the member's group and, with
/// representatives, how each of them is doing today.
class DailyChallengeCompetitionStandingsScreen extends StatelessWidget {
  const DailyChallengeCompetitionStandingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final provider = context.watch<DailyChallengeCompetitionProvider>();
    final d = provider.detail.value;
    if (d == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    final c = d.competition;
    final started = d.standings.isNotEmpty;
    final day = DateTime.now().difference(c.startsOn).inDays + 1;
    final total = c.endsOn.difference(c.startsOn).inDays + 1;
    final kicker = c.stage == CompetitionStage.active
        ? '${c.name} · ${context.tr('Ronda {r} de {t}').replaceAll('{r}', '${day.clamp(1, total)}').replaceAll('{t}', '$total')}'
        : c.name;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Clasificación'))),
      body: ChallengeReadable(child: RefreshIndicator(
        onRefresh: () => provider.load(c.id, silent: true),
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 24), children: [
          Text(kicker, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: cs.onSurfaceVariant)),
          const SizedBox(height: 12),
          if (!started)
            Text(
              context.tr('La clasificación aparece cuando empiece la competencia, el {date}.').replaceAll('{date}', MaterialLocalizations.of(context).formatMediumDate(c.startsOn)),
              style: TextStyle(fontSize: 15, height: 1.45, color: cs.onSurfaceVariant),
            )
          else ...[
            CompetitionMyUnitCard(detail: d),
            const SizedBox(height: 18),
            CompetitionStandingsList(detail: d),
            if (c.hasRepresentatives) ...[
              const SizedBox(height: 22),
              CompetitionRepresentativesList(detail: d),
              const SizedBox(height: 10),
              Text(
                context
                    .tr('El puntaje de la {unit} es el promedio de sus representantes. Anímalos: los demás miembros no responden estas preguntas.')
                    .replaceAll('{unit}', CompetitionLabels.unit(context, c)),
                style: TextStyle(fontSize: 13, height: 1.4, color: cs.onSurfaceVariant),
              ),
            ],
          ],
        ]),
      )),
    );
  }
}
