import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/daily_challenge.dart';
import '../../providers/daily_challenge_provider.dart';
import '../../widgets/daily_challenge/challenge_confirm_dialog.dart';
import '../../widgets/daily_challenge/challenge_labels.dart';
import '../../widgets/daily_challenge/challenge_option_button.dart';
import '../../widgets/daily_challenge/challenge_single_attempt_note.dart';
import '../../widgets/daily_challenge/motion/challenge_fade_in.dart';
import '../../widgets/daily_challenge/motion/challenge_motion.dart';
import 'daily_challenge_result_screen.dart';
import 'daily_challenge_routes.dart';

/// One question with large options. The answer is sent after confirming.
class DailyChallengeQuestionScreen extends StatefulWidget {
  final DailyChallengeQuestion question;
  final bool isPractice;

  const DailyChallengeQuestionScreen({
    super.key,
    required this.question,
    this.isPractice = false,
  });

  @override
  State<DailyChallengeQuestionScreen> createState() => _QuestionScreenState();
}

class _QuestionScreenState extends State<DailyChallengeQuestionScreen> {
  int? _selected;

  Future<void> _submit() async {
    final q = widget.question;
    final option = q.optionById(_selected);
    if (option == null) return;
    final ok = await confirmChallengeAnswer(context, option: option, isPractice: widget.isPractice);
    if (!ok || !mounted) return;

    final provider = context.read<DailyChallengeProvider>();
    final result = await provider.answer(question: q, optionId: option.id);
    if (!mounted) return;
    if (result != null) result.answer.isCorrect ? HapticFeedback.mediumImpact() : HapticFeedback.lightImpact();
    if (result == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(provider.submitError ?? '')));
      return;
    }
    replaceDailyChallenge(
      context,
      DailyChallengeResultScreen(question: q, answer: result.answer, nextQuestionId: result.nextQuestionId, events: result.events),
    );
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.question;
    final submitting = context.watch<DailyChallengeProvider>().submitting;
    final subtitle = ChallengeLabels.difficultyWithPoints(context, q.difficulty, q.points);

    return Scaffold(
      appBar: AppBar(
        title: Text(q.total > 1 ? ChallengeLabels.questionOf(context, q.number, q.total) : context.tr('Pregunta de hoy')),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(20),
          child: Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(widget.isPractice ? '${context.tr('Práctica')} · $subtitle' : subtitle)),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: staggered([
          Text(q.question ?? '', style: const TextStyle(fontSize: 24, height: 1.3, fontWeight: FontWeight.w700)),
          const SizedBox(height: 20),
          for (final option in q.options) ...[
            ChallengeOptionButton(
              option: option,
              selected: option.id == _selected,
              onTap: submitting ? null : () => setState(() => _selected = option.id),
            ),
            const SizedBox(height: 12),
          ],
          ChallengeSingleAttemptNote(isPractice: widget.isPractice),
        ]),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton(
          onPressed: _selected == null || submitting ? null : _submit,
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56), textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          child: AnimatedSwitcher(
            duration: ChallengeMotion.of(context, ChallengeMotion.quick),
            child: submitting
                ? const SizedBox.square(key: ValueKey('busy'), dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
                : Text(_selected == null ? context.tr('Elige una opción') : context.tr('Confirmar respuesta'), key: ValueKey(_selected == null)),
          ),
        ),
      ),
    );
  }
}
