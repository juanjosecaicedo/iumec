import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/daily_challenge.dart';
import '../../providers/daily_challenge_provider.dart';
import '../../widgets/daily_challenge/challenge_labels.dart';
import '../../widgets/daily_challenge/adaptive/challenge_split_layout.dart';
import '../../widgets/daily_challenge/passage/challenge_passage_body.dart';
import '../../widgets/daily_challenge/passage/passage_answer_controller.dart';
import '../../widgets/daily_challenge/play/challenge_hold_button.dart';
import 'daily_challenge_result_screen.dart';
import 'daily_challenge_routes.dart';
import '../../widgets/games/game_feel.dart';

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
    final provider = context.read<DailyChallengeProvider>();
    final result = await provider.answer(question: widget.question, words: words);
    if (!mounted) return;
    if (result == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(provider.submitError ?? '')));
      return;
    }
    result.answer.isCorrect ? GameFeel.strong() : GameFeel.light();
    replaceDailyChallenge(
      context,
      DailyChallengeResultScreen(question: widget.question, answer: result.answer, nextQuestionId: result.nextQuestionId, events: result.events, fresh: true),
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
        builder: (context, _) => ChallengeSplitLayout(
          primary: [ChallengePassageSheet(question: q, answer: _answer)],
          secondary: [
            const SizedBox(height: 16),
            ChallengePassageInput(answer: _answer, enabled: !submitting),
          ],
          action: ChallengeHoldButton(
            idleLabel: 'Completa los espacios',
            label: 'Mantén presionado para comprobar',
            ready: _answer.ready,
            busy: submitting,
            note: widget.isPractice ? 'Es práctica: no suma puntos ni racha.' : 'Solo tienes un intento',
            onDone: _submit,
          ),
        ),
      ),
    );
  }
}
