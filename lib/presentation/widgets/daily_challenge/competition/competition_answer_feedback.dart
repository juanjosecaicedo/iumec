import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_challenge.dart';
import '../challenge_explanation_card.dart';
import '../motion/challenge_answer_icon.dart';
import '../passage/challenge_passage_result.dart';

/// Right or wrong (animated), the points it adds and the explanation, then "Siguiente".
class CompetitionAnswerFeedback extends StatelessWidget {
  final DailyChallengeQuestion question;
  final bool last;
  final VoidCallback onNext;

  const CompetitionAnswerFeedback({super.key, required this.question, required this.last, required this.onNext});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final a = question.answer!;
    final right = question.options.where((o) => o.id == a.correctOptionId).firstOrNull;

    return Column(children: [
      Expanded(
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 24, 20, 24), children: [
          Row(children: [
            // Keyed by question so it plays again on each answer of the round.
            ChallengeAnswerIcon(key: ValueKey(question.id), correct: a.isCorrect, size: 56),
            const SizedBox(width: 16),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                  a.isCorrect ? context.tr('¡Correcto!') : context.tr('No era esa'),
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: a.isCorrect ? cs.primary : cs.onSurface),
                ),
                Text(
                  context.tr('+{n} para tu grupo').replaceAll('{n}', '${a.pointsAwarded}'),
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: cs.onSurfaceVariant),
                ),
              ]),
            ),
          ]),
          const SizedBox(height: 18),
          if (a.passage != null)
            ChallengePassageResult(answer: a.passage!, source: question.passage?.source)
          else if (!a.isCorrect && right != null)
            Text(
              context.tr('Respuesta correcta: {a}').replaceAll('{a}', '${right.letter}. ${right.text}'),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          const SizedBox(height: 16),
          ChallengeExplanationCard(explanation: a.explanation, reference: a.reference),
        ]),
      ),
      SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton(
          onPressed: onNext,
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
          child: Text(last ? context.tr('Terminar la ronda') : context.tr('Siguiente pregunta')),
        ),
      ),
    ]);
  }
}
