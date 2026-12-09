import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_challenge_competition.dart';
import 'competition_labels.dart';

/// Optional message for the voters and the commitment to answer every day.
class CompetitionApplyForm extends StatefulWidget {
  final ChallengeCompetitionDetail detail;
  final bool busy;
  final ValueChanged<String> onSubmit;

  const CompetitionApplyForm({super.key, required this.detail, required this.busy, required this.onSubmit});

  @override
  State<CompetitionApplyForm> createState() => _ApplyFormState();
}

class _ApplyFormState extends State<CompetitionApplyForm> {
  final _pitch = TextEditingController();
  bool _committed = false;

  @override
  void dispose() {
    _pitch.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final d = widget.detail;
    final c = d.competition;
    String t(String s) => context.tr(s)
        .replaceAll('{unit}', CompetitionLabels.unit(context, c))
        .replaceAll('{vote}', CompetitionLabels.range(context, d.votingStartOn, d.votingEndOn))
        .replaceAll('{days}', CompetitionLabels.range(context, c.startsOn, c.endsOn))
        .replaceAll('{n}', '${c.seats}')
        .replaceAll('{q}', '${d.questionsPerDay}');

    return ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 24), children: [
      Text('${c.name} · ${d.myUnit.name}', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: cs.onSurfaceVariant)),
      const SizedBox(height: 4),
      Text(t('Representa a tu {unit}'), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
      const SizedBox(height: 8),
      Text(
        t('Tu {unit} elige por votación ({vote}). Si quedas entre los {n} más votados, responderás {q} preguntas al día ({days}).'),
        style: TextStyle(fontSize: 15, height: 1.45, color: cs.onSurfaceVariant),
      ),
      const SizedBox(height: 20),
      Text(t('¿Por qué quieres representarla? (opcional, la verán al votar)'), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
      const SizedBox(height: 8),
      TextField(
        controller: _pitch,
        maxLength: 140,
        minLines: 3,
        maxLines: 4,
        enabled: !widget.busy,
        decoration: InputDecoration(hintText: t('Ej.: Leo un capítulo cada mañana.'), border: const OutlineInputBorder()),
      ),
      CheckboxListTile(
        value: _committed,
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.leading,
        onChanged: widget.busy ? null : (v) => setState(() => _committed = v ?? false),
        title: Text(t('Me comprometo a responder las preguntas de la competencia cada día ({days}).'), style: const TextStyle(fontSize: 14)),
      ),
      const SizedBox(height: 16),
      FilledButton(
        onPressed: !_committed || widget.busy ? null : () => widget.onSubmit(_pitch.text),
        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
        child: widget.busy
            ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
            : Text(t('Enviar postulación')),
      ),
    ]);
  }
}
