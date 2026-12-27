import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge_passage.dart';
import 'review_missed_word.dart';
import 'review_word.dart';

/// The whole passage with its hidden words in green or red, the version of
/// the Bible and, for each one missed, the word given and the right one.
class ReviewPassage extends StatelessWidget {
  final DailyChallengePassageAnswer answer;
  final String? version;

  const ReviewPassage({super.key, required this.answer, this.version});

  bool _right(int blank) => answer.results.elementAtOrNull(blank) ?? false;

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    final style = GamePalette.text(18, weight: FontWeight.w500, height: 1.5, color: c.ink);
    final words = answer.text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    final source = version ?? '';

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Wrap(spacing: 5, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
        for (final (i, word) in words.indexed)
          if (answer.blankIndexes.indexOf(i) case final blank when blank >= 0)
            ReviewWord(text: word, right: _right(blank), style: style)
          else
            Text(word, style: style),
      ]),
      if (source.isNotEmpty) ...[const SizedBox(height: 8), Text(source, style: GamePalette.text(13, color: c.muted))],
      for (final (i, expected) in answer.expected.indexed)
        if (!_right(i)) ...[
          const SizedBox(height: 12),
          ReviewMissedWord(given: answer.given.elementAtOrNull(i) ?? '', expected: expected),
        ],
    ]);
  }
}
