import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/daily_challenge_competition_provider.dart';
import '../../../widgets/daily_challenge/competition/competition_applied_view.dart';
import '../../../widgets/daily_challenge/competition/competition_apply_form.dart';
import '../../../widgets/daily_challenge/adaptive/challenge_breakpoints.dart';

/// Apply to represent the member's church or cell, or see the application sent.
class DailyChallengeCompetitionApplyScreen extends StatelessWidget {
  const DailyChallengeCompetitionApplyScreen({super.key});

  void _feedback(BuildContext context, bool ok, String done) {
    final provider = context.read<DailyChallengeCompetitionProvider>();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? context.tr(done) : context.tr(provider.actionError ?? ''))));
  }

  Future<bool> _confirmWithdraw(BuildContext context) async =>
      await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(ctx.tr('¿Retirar tu postulación?')),
          content: Text(ctx.tr('Ya no podrán votar por ti. Puedes volver a postularte mientras la postulación esté abierta.')),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(ctx.tr('Cancelar'))),
            TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: Text(ctx.tr('Retirar'))),
          ],
        ),
      ) ??
      false;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DailyChallengeCompetitionProvider>();
    final d = provider.detail.value;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Postularme'))),
      body: ChallengeReadable(child: d == null
          ? const Center(child: CircularProgressIndicator())
          : d.hasApplied
              ? CompetitionAppliedView(
                  detail: d,
                  busy: provider.busy,
                  onBack: () => Navigator.of(context).pop(),
                  onWithdraw: () async {
                    if (!await _confirmWithdraw(context)) return;
                    final ok = await provider.withdraw();
                    if (context.mounted) _feedback(context, ok, 'Retiraste tu postulación.');
                  },
                )
              : CompetitionApplyForm(
                  detail: d,
                  busy: provider.busy,
                  onSubmit: (pitch) async {
                    final ok = await provider.apply(pitch: pitch);
                    if (context.mounted) _feedback(context, ok, '¡Postulación enviada!');
                  },
                )),
    );
  }
}
