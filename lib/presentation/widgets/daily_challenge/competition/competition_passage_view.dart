import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_challenge.dart';
import '../passage/challenge_passage_body.dart';
import '../passage/passage_answer_controller.dart';

/// A passage to complete in the round, reusing the daily challenge passage widgets.
class CompetitionPassageView extends StatefulWidget {
  final DailyChallengeQuestion question;
  final Widget header;
  final bool busy;
  final ValueChanged<List<String>> onAnswer;

  const CompetitionPassageView({super.key, required this.question, required this.header, required this.busy, required this.onAnswer});

  @override
  State<CompetitionPassageView> createState() => _PassageViewState();
}

class _PassageViewState extends State<CompetitionPassageView> {
  late final PassageAnswerController _answer = PassageAnswerController(widget.question.passage!);

  @override
  void dispose() {
    _answer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _answer,
      builder: (context, _) => Column(children: [
        Expanded(
          child: ChallengePassageBody(
            question: widget.question,
            answer: _answer,
            enabled: !widget.busy,
            footer: widget.header,
          ),
        ),
        SafeArea(
          minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: FilledButton(
            onPressed: !_answer.ready || widget.busy ? null : () => widget.onAnswer(_answer.words),
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
            child: widget.busy
                ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
                : Text(context.tr('Comprobar')),
          ),
        ),
      ]),
    );
  }
}
