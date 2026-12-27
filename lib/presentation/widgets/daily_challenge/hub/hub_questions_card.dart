import 'package:material_ui/material_ui.dart';
import '../../../../core/game_audio/game_sound.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge.dart';
import '../../../../domain/entities/daily_challenge_summary.dart';
import '../../games/game_feel.dart';
import '../../games/stage/game_panel_title.dart';
import 'hub_question_dot.dart';
import 'hub_question_note.dart';

/// Today's questions as a path of circles; touching one shows it below, with
/// its answer.
class HubQuestionsCard extends StatefulWidget {
  final DailyChallengeToday today;
  final ValueChanged<DailyChallengeQuestion> onOpen;

  const HubQuestionsCard({super.key, required this.today, required this.onOpen});

  @override
  State<HubQuestionsCard> createState() => _HubQuestionsCardState();
}

class _HubQuestionsCardState extends State<HubQuestionsCard> {
  int? _picked;

  @override
  void didUpdateWidget(HubQuestionsCard old) {
    super.didUpdateWidget(old);
    // A question was answered: the note follows to the next one.
    if (old.today.answeredCount != widget.today.answeredCount) _picked = null;
  }

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    final questions = widget.today.questions;
    final open = questions.indexWhere((q) => q.isCurrent);
    final at = (_picked ?? (open < 0 ? questions.length - 1 : open)).clamp(0, questions.length - 1);
    final count = context.tr('{done} de {total}').replaceAll('{done}', '${widget.today.answeredCount}').replaceAll('{total}', '${questions.length}');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), border: Border.all(color: c.line)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        GamePanelTitle(context.tr('Preguntas de hoy'), note: count, strongNote: true),
        const SizedBox(height: 12),
        LayoutBuilder(builder: (context, box) {
          // Five to a row, in columns of the same width.
          final width = (box.maxWidth - 4 * 6) / 5;
          return Wrap(spacing: 6, runSpacing: 10, children: [
            for (final (i, q) in questions.indexed)
              SizedBox(
                width: width,
                child: HubQuestionDot(
                  question: q,
                  index: i,
                  selected: i == at,
                  onTap: () {
                    GameFeel.solo(GameSound.letter, step: i);
                    setState(() => _picked = i);
                  },
                ),
              ),
          ]);
        }),
        const SizedBox(height: 12),
        HubQuestionNote(question: questions[at], onOpen: () => widget.onOpen(questions[at])),
      ]),
    );
  }
}
