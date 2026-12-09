import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_challenge_competition.dart';
import 'competition_labels.dart';

enum CompetitionAction { apply, vote, elected, round, standings }

/// Texts and target of the action card for each stage.
class CompetitionActionCopy {
  final String? kicker;
  final String title;
  final String body;
  final String button;
  final CompetitionAction action;
  final bool highlighted;

  const CompetitionActionCopy(this.kicker, this.title, this.body, this.button, this.action, {this.highlighted = false});

  factory CompetitionActionCopy.of(BuildContext context, ChallengeCompetitionDetail d) {
    final c = d.competition;
    final unitName = d.myUnit.name;
    String t(String text) => context.tr(text).replaceAll('{unit}', unitName).replaceAll('{n}', '${c.seats}');
    final m = MaterialLocalizations.of(context);

    switch (c.stage) {
      case CompetitionStage.applications when !d.hasApplied:
        return CompetitionActionCopy(
          '${t('Postulación abierta')} · ${CompetitionLabels.closesIn(context, d.applicationsEndOn).toLowerCase()}',
          t('¿Quieres representar a {unit}?'),
          '${t('Los representantes responden las preguntas de la competencia por todo el grupo.')} '
              '${context.tr('Hay {c} postulados para {n} puestos.').replaceAll('{c}', '${d.candidates.length}').replaceAll('{n}', '${c.seats}')}',
          t('Postularme'),
          CompetitionAction.apply,
          highlighted: true,
        );
      case CompetitionStage.applications:
        return CompetitionActionCopy(t('Ya estás postulado'), t('La votación abre el {date}').replaceAll('{date}', d.votingStartOn == null ? '' : m.formatMediumDate(d.votingStartOn!)),
            t('Invita a {unit} a votar. Te avisaremos cuando abra.'), t('Ver postulados'), CompetitionAction.vote);
      case CompetitionStage.voting:
        final left = d.vote?.votesLeft ?? 0;
        return CompetitionActionCopy(
          '${t('Votación abierta')} · ${CompetitionLabels.closesIn(context, d.votingEndOn).toLowerCase()}',
          t('Elige a los {n} representantes de {unit}'),
          left > 0 ? context.tr('Te quedan {v} votos.').replaceAll('{v}', '$left') : t('Ya usaste todos tus votos. Puedes cambiarlos hasta el cierre.'),
          left > 0 ? t('Votar') : t('Ver mis votos'),
          CompetitionAction.vote,
          highlighted: left > 0,
        );
      case CompetitionStage.scheduled when c.hasRepresentatives:
        final me = d.myCandidacy?.elected ?? false;
        return CompetitionActionCopy(null, me ? t('¡Fuiste elegido!') : t('Representantes de {unit}'),
            t('La competencia empieza el {date}.').replaceAll('{date}', m.formatMediumDate(c.startsOn)), t('Ver representantes'), CompetitionAction.elected,
            highlighted: me);
      case CompetitionStage.scheduled:
        return CompetitionActionCopy(null, t('Empieza el {date}').replaceAll('{date}', m.formatMediumDate(c.startsOn)),
            t('Cada punto del reto diario que ganes suma a {unit}.'), t('Ver clasificación'), CompetitionAction.standings);
      case CompetitionStage.active when d.round != null:
        final r = d.round!;
        return CompetitionActionCopy(
          context.tr('Ronda {r} de {t}').replaceAll('{r}', '${r.number}').replaceAll('{t}', '${r.rounds}'),
          r.done ? t('¡Ronda de hoy completa!') : t('Responde la ronda de hoy'),
          context.tr('{a} de {q} preguntas · +{p} hoy').replaceAll('{a}', '${r.answered}').replaceAll('{q}', '${r.total}').replaceAll('{p}', '${r.pointsToday}'),
          r.done ? t('Ver clasificación') : t('Responder ahora'),
          r.done ? CompetitionAction.standings : CompetitionAction.round,
          highlighted: !r.done,
        );
      default:
        final rank = d.myUnit.rank;
        return CompetitionActionCopy(
          c.stage == CompetitionStage.finished ? t('Competencia terminada') : null,
          rank == null
              ? unitName
              : context.tr(c.stage == CompetitionStage.finished ? '{unit} quedó {r}.º de {t}' : '{unit} va {r}.º de {t}').replaceAll('{unit}', unitName).replaceAll('{r}', '$rank').replaceAll('{t}', '${c.totalUnits}'),
          c.hasRepresentatives ? t('Anima a tus representantes: solo ellos responden las preguntas.') : t('Cada punto del reto diario suma a {unit}.'),
          t('Ver clasificación'),
          CompetitionAction.standings,
        );
    }
  }
}
