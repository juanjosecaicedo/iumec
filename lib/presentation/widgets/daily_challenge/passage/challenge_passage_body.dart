import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_challenge.dart';
import '../game/challenge_game_card.dart';
import 'challenge_passage_bank.dart';
import 'challenge_passage_text.dart';
import 'passage_answer_controller.dart';

/// The passage card, then the word bank (or the typing hint) and a footer,
/// in one list.
class ChallengePassageBody extends StatelessWidget {
  final DailyChallengeQuestion question;
  final PassageAnswerController answer;
  final bool enabled;
  final Widget footer;

  const ChallengePassageBody({
    super.key,
    required this.question,
    required this.answer,
    required this.enabled,
    required this.footer,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        ChallengePassageSheet(question: question, answer: answer),
        const SizedBox(height: 16),
        ChallengePassageInput(answer: answer, enabled: enabled),
        const SizedBox(height: 16),
        footer,
      ],
    );
  }
}

/// The instruction and the passage with its blanks.
class ChallengePassageSheet extends StatelessWidget {
  final DailyChallengeQuestion question;
  final PassageAnswerController answer;

  const ChallengePassageSheet({super.key, required this.question, required this.answer});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final passage = answer.passage;
    final instruction = question.question;

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (instruction != null && instruction.isNotEmpty) ...[
        Text(instruction, style: const TextStyle(fontSize: 20, height: 1.3, fontWeight: FontWeight.w700)),
        const SizedBox(height: 14),
      ],
      ChallengeGameCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (passage.source.isNotEmpty) ...[
              Text(passage.source, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: cs.primary)),
              const SizedBox(height: 12),
            ],
            ChallengePassageText(controller: answer),
          ],
        ),
      ),
    ]);
  }
}

/// The word bank, or the typing hint on the hard level.
class ChallengePassageInput extends StatelessWidget {
  final PassageAnswerController answer;
  final bool enabled;

  const ChallengePassageInput({super.key, required this.answer, required this.enabled});

  @override
  Widget build(BuildContext context) {
    if (!answer.passage.typing) return ChallengePassageBank(controller: answer, enabled: enabled);
    return Text(
      context.tr('Cada espacio muestra la primera letra. No importan las tildes ni las mayúsculas.'),
      style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurfaceVariant),
    );
  }
}
