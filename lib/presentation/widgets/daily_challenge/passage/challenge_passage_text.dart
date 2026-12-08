import 'package:material_ui/material_ui.dart';
import '../../../../domain/entities/daily_challenge_passage.dart';
import 'challenge_passage_blank.dart';
import 'challenge_passage_input.dart';
import 'passage_answer_controller.dart';

/// The passage word by word, with a blank (bank) or a text field (typing)
/// where each hidden word goes. Punctuation after a blank stays beside it.
class ChallengePassageText extends StatelessWidget {
  final PassageAnswerController controller;

  const ChallengePassageText({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final segments = controller.passage.segments;
    final pieces = <Widget>[];

    for (var i = 0; i < segments.length; i++) {
      final segment = segments[i];
      if (segment.isBlank) {
        final next = i + 1 < segments.length ? segments[i + 1] : null;
        final attached = next != null && next.attached ? next.text : null;
        pieces.add(Row(
          mainAxisSize: MainAxisSize.min,
          children: [_blank(segment), if (attached != null) _word(attached)],
        ));
        if (attached != null) i++;
      } else {
        pieces.addAll((segment.text ?? '').split(' ').where((w) => w.isNotEmpty).map(_word));
      }
    }

    return Wrap(
      spacing: 5,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: pieces,
    );
  }

  Widget _word(String word) => Text(word, style: const TextStyle(fontSize: 18, height: 1.4, fontWeight: FontWeight.w500));

  Widget _blank(PassageSegment segment) {
    final index = segment.blank!;
    final passage = controller.passage;
    if (passage.typing) {
      return ChallengePassageInput(
        number: index,
        controller: controller.typed[index],
        hint: segment.hint,
        length: segment.length,
        last: index == passage.blanks - 1,
      );
    }
    return ChallengePassageBlank(
      number: index,
      word: controller.wordAt(index),
      isNext: controller.nextEmpty == index,
      length: segment.length,
      onClear: () => controller.clear(index),
    );
  }
}
