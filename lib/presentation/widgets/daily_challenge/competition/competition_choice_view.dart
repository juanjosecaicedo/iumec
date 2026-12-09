import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_challenge.dart';
import '../challenge_labels.dart';
import '../challenge_option_button.dart';

/// A multiple-choice question of the round: reference, options and "Responder".
class CompetitionChoiceView extends StatefulWidget {
  final DailyChallengeQuestion question;
  final String? reference;
  final Widget header;
  final bool busy;
  final ValueChanged<int> onAnswer;

  const CompetitionChoiceView({super.key, required this.question, this.reference, required this.header, required this.busy, required this.onAnswer});

  @override
  State<CompetitionChoiceView> createState() => _ChoiceViewState();
}

class _ChoiceViewState extends State<CompetitionChoiceView> {
  int? _selected;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final q = widget.question;

    return Column(children: [
      Expanded(
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 24), children: [
          widget.header,
          const SizedBox(height: 18),
          Text(
            [widget.reference, ChallengeLabels.difficultyWithPoints(context, q.difficulty, q.points)].whereType<String>().join(' · '),
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 6),
          Text(q.question ?? '', style: const TextStyle(fontSize: 22, height: 1.3, fontWeight: FontWeight.w700)),
          const SizedBox(height: 18),
          for (final option in q.options) ...[
            ChallengeOptionButton(
              option: option,
              selected: option.id == _selected,
              onTap: widget.busy ? null : () => setState(() => _selected = option.id),
            ),
            const SizedBox(height: 12),
          ],
        ]),
      ),
      SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton(
          onPressed: _selected == null || widget.busy ? null : () => widget.onAnswer(_selected!),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
          child: widget.busy
              ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
              : Text(_selected == null ? context.tr('Elige una opción') : context.tr('Responder ahora')),
        ),
      ),
    ]);
  }
}
