import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../domain/entities/daily_challenge.dart';
import '../../providers/daily_challenge_provider.dart';
import '../../widgets/daily_challenge/motion/challenge_motion.dart';
import '../../widgets/daily_challenge/passage/passage_action.dart';
import '../../widgets/daily_challenge/passage/passage_after.dart';
import '../../widgets/daily_challenge/passage/passage_answer_controller.dart';
import '../../widgets/daily_challenge/passage/passage_board.dart';
import '../../widgets/daily_challenge/passage/passage_flights.dart';
import '../../widgets/daily_challenge/passage/passage_play_controller.dart';
import '../../widgets/daily_challenge/passage/passage_title.dart';
import '../../widgets/daily_challenge/play/challenge_play_bar.dart';
import '../../widgets/daily_challenge/play/challenge_play_layout.dart';
import '../../widgets/games/game_feel.dart';

/// Complete the passage: words fly from the bank to their blanks (or are
/// written, on hard). Once sent they are checked one by one, right there.
class DailyChallengePassageScreen extends StatefulWidget {
  final DailyChallengeQuestion question;
  final bool isPractice;

  const DailyChallengePassageScreen({super.key, required this.question, this.isPractice = false});

  @override
  State<DailyChallengePassageScreen> createState() => _PassageScreenState();
}

class _PassageScreenState extends State<DailyChallengePassageScreen> {
  late final PassageAnswerController _answer = PassageAnswerController(widget.question.passage!);
  late final PassagePlayController _play = PassagePlayController(widget.question);

  @override
  void initState() {
    super.initState();
    GameFeel.sound?.enterGame();
  }

  @override
  void dispose() {
    GameFeel.sound?.leaveGame();
    _play.dispose();
    _answer.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final messenger = ScaffoldMessenger.of(context);
    final error = await _play.send(context.read<DailyChallengeProvider>(), _answer.words, calm: ChallengeMotion.reduced(context));
    if (error != null) messenger.showSnackBar(SnackBar(content: Text(error)));
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.question;
    return Scaffold(
      body: ListenableBuilder(
        listenable: Listenable.merge([_answer, _play]),
        builder: (context, _) => PassageFlights(
          answer: _answer,
          builder: (flights) => ChallengePlayLayout(
            climb: _play.climb,
            top: 0.24,
            bar: ChallengePlayBar(done: _play.asking ? q.number - 1 : q.number, total: q.total),
            question: PassageTitle(question: q, isPractice: widget.isPractice),
            options: [
              PassageBoard(answer: _answer, play: _play, flights: flights),
              if (_play.phase == PassagePhase.done) PassageAfter(result: _play.result!),
            ],
            action: PassageAction(answer: _answer, play: _play, flights: flights, isPractice: widget.isPractice, onSend: _submit),
          ),
        ),
      ),
    );
  }
}
