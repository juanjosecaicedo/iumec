import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge_passage.dart';
import '../adaptive/challenge_breakpoints.dart';
import 'challenge_passage_input.dart';
import 'passage_answer_controller.dart';
import 'passage_blank.dart';
import 'passage_flights.dart';
import 'passage_play_controller.dart';
import 'passage_tones.dart';

/// The passage word by word with its blanks, or a text field in each one on
/// the hard level, and the version of the Bible below.
class PassageBoard extends StatelessWidget {
  final PassageAnswerController answer;
  final PassagePlayController play;
  final PassageFlightsState flights;

  const PassageBoard({super.key, required this.answer, required this.play, required this.flights});

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    final size = ChallengeBreakpoints.isWide(MediaQuery.sizeOf(context).width) ? 21.0 : 19.0;
    final style = GamePalette.text(size, weight: FontWeight.w500, height: 1.5, color: c.ink);
    final segments = answer.passage.segments;
    final pieces = <Widget>[];
    for (var i = 0; i < segments.length; i++) {
      final segment = segments[i];
      if (!segment.isBlank) {
        pieces.addAll((segment.text ?? '').split(' ').where((w) => w.isNotEmpty).map((w) => Text(w, style: style)));
        continue;
      }
      // The comma or the period after a blank stays beside it.
      final next = i + 1 < segments.length ? segments[i + 1] : null;
      final mark = next != null && next.attached ? next.text : null;
      pieces.add(Row(mainAxisSize: MainAxisSize.min, children: [
        Flexible(child: _blank(segment, size)),
        if (mark != null) Text(mark, style: style),
      ]));
      if (mark != null) i++;
    }

    final version = answer.passage.version ?? '';
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Wrap(spacing: 5, runSpacing: 5, crossAxisAlignment: WrapCrossAlignment.center, children: pieces),
      if (version.isNotEmpty) ...[const SizedBox(height: 10), Text(version, style: GamePalette.text(13, color: c.muted))],
    ]);
  }

  Widget _blank(PassageSegment segment, double size) {
    final i = segment.blank!;
    final right = play.verdictOf(i);
    if (answer.passage.typing && right == null) {
      return AbsorbPointer(
        absorbing: !play.asking,
        child: ChallengePassageInput(
          number: i,
          controller: answer.typed[i],
          hint: segment.hint,
          length: segment.length,
          last: i == answer.passage.blanks - 1,
        ),
      );
    }
    final picked = answer.passage.typing ? null : answer.pickedAt(i);
    final landed = picked != null && !flights.inAir(picked);
    return KeyedSubtree(
      key: flights.blankKey(i),
      child: PassageBlank(
        number: i,
        word: right != null ? play.expectedAt(i) : (landed ? answer.wordAt(i) : null),
        tone: picked == null ? null : passageTone(picked),
        isNext: play.asking && !answer.passage.typing && answer.nextEmpty == i,
        right: right,
        fontSize: size,
        onClear: play.asking ? () => answer.clear(i) : null,
      ),
    );
  }
}
