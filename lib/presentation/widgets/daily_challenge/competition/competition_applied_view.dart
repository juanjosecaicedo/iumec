import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_challenge_competition.dart';
import 'competition_labels.dart';

/// The application was sent: when voting opens and, while it can, withdraw it.
class CompetitionAppliedView extends StatelessWidget {
  final ChallengeCompetitionDetail detail;
  final bool busy;
  final VoidCallback onBack;
  final VoidCallback onWithdraw;

  const CompetitionAppliedView({super.key, required this.detail, required this.busy, required this.onBack, required this.onWithdraw});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final d = detail;
    final opens = d.votingStartOn == null ? '' : MaterialLocalizations.of(context).formatFullDate(d.votingStartOn!);
    final canWithdraw = d.stage == CompetitionStage.applications;

    return ListView(padding: const EdgeInsets.fromLTRB(24, 40, 24, 24), children: [
      Center(
        child: Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(shape: BoxShape.circle, color: cs.primaryContainer),
          child: Icon(Icons.how_to_reg_outlined, size: 36, color: cs.primary),
        ),
      ),
      const SizedBox(height: 18),
      Text(context.tr('Ya estás postulado'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
      const SizedBox(height: 8),
      Text(
        context
            .tr('Te avisaremos cuando abra la votación, el {date}. Invita a tu {unit} a votar.')
            .replaceAll('{date}', opens)
            .replaceAll('{unit}', CompetitionLabels.unit(context, d.competition)),
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 15, height: 1.45, color: cs.onSurfaceVariant),
      ),
      if (d.myCandidacy?.pitch != null) ...[
        const SizedBox(height: 16),
        Text('«${d.myCandidacy!.pitch!}»', textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, fontStyle: FontStyle.italic)),
      ],
      const SizedBox(height: 28),
      FilledButton(onPressed: onBack, style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)), child: Text(context.tr('Volver a la competencia'))),
      if (canWithdraw) ...[
        const SizedBox(height: 8),
        TextButton(
          onPressed: busy ? null : onWithdraw,
          style: TextButton.styleFrom(foregroundColor: cs.error),
          child: Text(context.tr('Retirar mi postulación')),
        ),
      ],
    ]);
  }
}
