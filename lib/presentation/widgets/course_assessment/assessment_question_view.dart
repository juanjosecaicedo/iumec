import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/course_assessment.dart';
import '../../../domain/entities/daily_challenge.dart';
import '../daily_challenge/challenge_option_button.dart';
import '../daily_challenge/motion/challenge_fade_in.dart';

/// The question in large type and its A–D options, same as the daily challenge.
class AssessmentQuestionView extends StatelessWidget {
  final AssessmentQuestion question;
  final int? selectedOptionId;
  final ValueChanged<int>? onSelect;

  const AssessmentQuestionView({
    super.key,
    required this.question,
    required this.selectedOptionId,
    this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final select = onSelect;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: staggered([
        Text(question.prompt, style: const TextStyle(fontSize: 22, height: 1.3, fontWeight: FontWeight.w700)),
        const SizedBox(height: 20),
        for (final option in question.options) ...[
          ChallengeOptionButton(
            option: DailyChallengeOption(id: option.id, letter: option.letter, text: option.text),
            selected: option.id == selectedOptionId,
            onTap: select == null ? null : () => select(option.id),
          ),
          const SizedBox(height: 12),
        ],
      ]),
    );
  }
}
