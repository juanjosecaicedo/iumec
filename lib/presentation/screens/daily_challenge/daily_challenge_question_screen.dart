import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/daily_challenge.dart';
import '../../providers/daily_challenge_provider.dart';
import '../../widgets/daily_challenge/adaptive/challenge_answer_shortcuts.dart';
import '../../widgets/daily_challenge/adaptive/challenge_keyboard_hint.dart';
import '../../widgets/daily_challenge/motion/challenge_motion.dart';
import '../../widgets/daily_challenge/play/challenge_hold_button.dart';
import '../../widgets/daily_challenge/play/challenge_next_button.dart';
import '../../widgets/daily_challenge/play/challenge_play_bar.dart';
import '../../widgets/daily_challenge/play/challenge_play_controller.dart';
import '../../widgets/daily_challenge/play/challenge_play_layout.dart';
import '../../widgets/daily_challenge/play/challenge_play_options.dart';
import '../../widgets/daily_challenge/play/challenge_question_title.dart';
import '../../widgets/daily_challenge/play/challenge_verdict.dart';
import '../../widgets/games/game_feel.dart';

/// One question in play: pick an option, hold the button to send it, and the
/// verdict lands right there, with the points, the explanation and the rewards.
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
  late final ChallengePlayController _play = ChallengePlayController(widget.question);

  @override
  void initState() {
    super.initState();
    GameFeel.sound?.enterGame();
  }

  @override
  void dispose() {
    GameFeel.sound?.leaveGame();
    _play.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final messenger = ScaffoldMessenger.of(context);
    final error = await _play.send(context.read<DailyChallengeProvider>(), calm: ChallengeMotion.reduced(context));
    if (error != null) messenger.showSnackBar(SnackBar(content: Text(error)));
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.question;
    return Scaffold(
      body: ListenableBuilder(
        listenable: _play,
        builder: (context, _) {
          final result = _play.phase == ChallengePlayPhase.done ? _play.result : null;
          return ChallengeAnswerShortcuts(
            count: q.options.length,
            onPick: _play.asking ? (i) => _play.pick(q.options[i].id) : null,
            onSubmit: _play.asking && _play.selected != null ? _submit : null,
            child: ChallengePlayLayout(
              risen: _play.revealed && _play.result!.answer.isCorrect,
              bar: ChallengePlayBar(done: _play.revealed ? q.number : q.number - 1, total: q.total),
              question: ChallengeQuestionTitle(question: q, isPractice: widget.isPractice),
              options: [
                ChallengePlayOptions(play: _play),
                if (result != null) ChallengeVerdict(result: result) else const ChallengeKeyboardHint(),
              ],
              action: result != null
                  ? ChallengeNextButton(answer: result.answer, nextQuestionId: result.nextQuestionId)
                  : ChallengeHoldButton(
                      idleLabel: 'Elige una opción',
                      label: 'Mantén presionado para responder',
                      ready: _play.selected != null,
                      busy: !_play.asking,
                      note: widget.isPractice ? 'Es práctica: no suma puntos ni racha.' : 'Solo tienes un intento',
                      onDone: _submit,
                    ),
            ),
          );
        },
      ),
    );
  }
}
