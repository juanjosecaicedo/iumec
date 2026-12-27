import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge.dart';

/// The question of the circle touched, with its right answer and reference.
/// Touching it opens the question or its explanation.
class HubQuestionNote extends StatelessWidget {
  final DailyChallengeQuestion question;
  final VoidCallback onOpen;

  const HubQuestionNote({super.key, required this.question, required this.onOpen});

  String _detail(BuildContext context) {
    final answer = question.answer;
    if (answer == null) return context.tr(question.isCurrent ? 'Te toca esta' : 'Se abre al responder la anterior');
    final passage = answer.passage;
    final solution = passage != null
        ? context.tr('{n} de {total} palabras correctas').replaceAll('{n}', '${passage.correctBlanks}').replaceAll('{total}', '${passage.totalBlanks}')
        : question.optionById(answer.correctOptionId ?? (answer.isCorrect ? answer.selectedOptionId : null))?.text;
    return [solution, if (passage == null) answer.reference].whereType<String>().where((s) => s.isNotEmpty).join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    final locked = question.isLocked;
    final title = locked ? context.tr('Pregunta {n}').replaceAll('{n}', '${question.number}') : question.title;
    return Material(
      color: c.soft,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: locked ? null : onOpen,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(children: [
            Expanded(
              child: Semantics(
                liveRegion: true,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: GamePalette.text(15, weight: FontWeight.w700, height: 20 / 15, color: c.ink)),
                  const SizedBox(height: 2),
                  Text(_detail(context), style: GamePalette.text(13, color: c.muted)),
                ]),
              ),
            ),
            if (!locked) Icon(Icons.chevron_right_rounded, size: 22, color: c.muted),
          ]),
        ),
      ),
    );
  }
}
