import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_challenge_passage.dart';
import '../game/challenge_game_card.dart';
import 'challenge_passage_word_row.dart';

/// After answering: how many words were right, the whole passage with each
/// hidden word marked, and the member's word next to the right one.
class ChallengePassageResult extends StatelessWidget {
  final DailyChallengePassageAnswer answer;
  final String? source;

  const ChallengePassageResult({super.key, required this.answer, this.source});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final words = answer.text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    final marks = <int, bool>{
      for (var i = 0; i < answer.blankIndexes.length; i++)
        answer.blankIndexes[i]: i < answer.results.length && answer.results[i],
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context
              .tr('{n} de {total} palabras correctas')
              .replaceAll('{n}', '${answer.correctBlanks}')
              .replaceAll('{total}', '${answer.totalBlanks}'),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 14),
        ChallengeGameCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (source != null && source!.isNotEmpty) ...[
                Text(source!, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: cs.primary)),
                const SizedBox(height: 10),
              ],
              Text.rich(
                TextSpan(children: [
                  for (var i = 0; i < words.length; i++)
                    TextSpan(
                      text: '${words[i]} ',
                      style: marks.containsKey(i)
                          ? TextStyle(
                              fontWeight: FontWeight.w800,
                              color: marks[i]! ? cs.primary : cs.error,
                              decoration: marks[i]! ? null : TextDecoration.underline,
                            )
                          : null,
                    ),
                ]),
                style: const TextStyle(fontSize: 17, height: 1.6),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        for (var i = 0; i < answer.expected.length; i++)
          ChallengePassageWordRow(
            given: i < answer.given.length ? answer.given[i] : '',
            expected: answer.expected[i],
            right: i < answer.results.length && answer.results[i],
          ),
      ],
    );
  }
}
