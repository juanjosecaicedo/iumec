import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/daily_challenge.dart';
import '../../providers/daily_challenge_provider.dart';
import '../../widgets/daily_challenge/challenge_labels.dart';
import '../../widgets/daily_challenge/challenge_single_attempt_note.dart';
import '../../widgets/daily_challenge/passage/challenge_passage_body.dart';
import '../../widgets/daily_challenge/passage/challenge_passage_confirm.dart';
import '../../widgets/daily_challenge/passage/passage_answer_controller.dart';
import 'daily_challenge_result_screen.dart';
import 'daily_challenge_routes.dart';

/// Complete the passage: tap words from the bank, or write them on hard.
class DailyChallengePassageScreen extends StatefulWidget {
  final DailyChallengeQuestion question;
  final bool isPractice;

  const DailyChallengePassageScreen({super.key, required this.question, this.isPractice = false});

  @override
  State<DailyChallengePassageScreen> createState() => _PassageScreenState();
}

class _PassageScreenState extends State<DailyChallengePassageScreen> {
  late final PassageAnswerController _answer = PassageAnswerController(widget.question.passage!);

  @override
  void dispose() {
    _answer.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final words = _answer.words;
    final ok = await confirmChallengePassage(context, words: words, isPractice: widget.isPractice);
    if (!ok || !mounted) return;

    final provider = context.read<DailyChallengeProvider>();
    final result = await provider.answer(question: widget.question, words: words);
    if (!mounted) return;
    if (result == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(provider.submitError ?? '')));
      return;
    }
    result.answer.isCorrect ? HapticFeedback.mediumImpact() : HapticFeedback.lightImpact();
    replaceDailyChallenge(
      context,
      DailyChallengeResultScreen(question: widget.question, answer: result.answer, nextQuestionId: result.nextQuestionId, events: result.events),
    );
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.question;
    final submitting = context.watch<DailyChallengeProvider>().submitting;
    final subtitle = '${ChallengeLabels.difficulty(context, q.difficulty)} · '
        '${context.tr('hasta +{n}').replaceAll('{n}', '${q.points}')}';

    return Scaffold(
      appBar: AppBar(
        title: Text(q.total > 1 ? ChallengeLabels.questionOf(context, q.number, q.total) : context.tr('Completa el pasaje')),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(20),
          child: Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(widget.isPractice ? '${context.tr('Práctica')} · $subtitle' : subtitle)),
        ),
      ),
      body: ListenableBuilder(
        listenable: _answer,
        builder: (context, _) => ChallengePassageBody(
          question: q,
          answer: _answer,
          enabled: !submitting,
          footer: ChallengeSingleAttemptNote(isPractice: widget.isPractice),
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: ListenableBuilder(
          listenable: _answer,
          builder: (context, _) => FilledButton(
            onPressed: !_answer.ready || submitting ? null : _submit,
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56), textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            child: submitting
                ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
                : Text(context.tr('Comprobar')),
          ),
        ),
      ),
    );
  }
}
