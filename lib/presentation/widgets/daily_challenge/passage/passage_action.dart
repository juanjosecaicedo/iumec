import 'package:material_ui/material_ui.dart';
import '../play/challenge_hold_button.dart';
import '../play/challenge_next_button.dart';
import 'passage_answer_controller.dart';
import 'passage_bank.dart';
import 'passage_flights.dart';
import 'passage_play_controller.dart';
import 'passage_verdict.dart';

/// Always in sight at the bottom: the bank and the button that sends the
/// words and, at the end, the verdict and what comes next.
class PassageAction extends StatelessWidget {
  final PassageAnswerController answer;
  final PassagePlayController play;
  final PassageFlightsState flights;
  final bool isPractice;
  final VoidCallback onSend;

  const PassageAction({super.key, required this.answer, required this.play, required this.flights, required this.isPractice, required this.onSend});

  String get _note {
    if (!answer.ready) {
      return answer.passage.typing
          ? 'Cada espacio muestra la primera letra. No importan las tildes ni las mayúsculas.'
          : 'Toca una palabra para ponerla. Toca un espacio para quitarla';
    }
    return isPractice ? 'Es práctica: no suma puntos ni racha.' : 'Solo tienes un intento';
  }

  @override
  Widget build(BuildContext context) {
    final result = play.result;
    if (play.phase == PassagePhase.done && result != null) {
      return Column(mainAxisSize: MainAxisSize.min, children: [
        PassageVerdict(answer: result.answer, perfectBonus: answer.passage.perfectBonus),
        const SizedBox(height: 10),
        ChallengeNextButton(answer: result.answer, nextQuestionId: result.nextQuestionId),
      ]);
    }
    return Column(mainAxisSize: MainAxisSize.min, children: [
      if (!answer.passage.typing) ...[
        PassageBank(answer: answer, flights: flights, enabled: play.asking),
        const SizedBox(height: 10),
      ],
      ChallengeHoldButton(
        idleLabel: 'Completa los espacios',
        label: 'Mantén presionado para comprobar',
        ready: answer.ready,
        busy: !play.asking,
        note: _note,
        onDone: onSend,
      ),
    ]);
  }
}
