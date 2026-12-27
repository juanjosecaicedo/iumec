import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../motion/challenge_confetti.dart';
import '../motion/challenge_count_up.dart';
import 'review_disc.dart';
import 'review_outcome.dart';

/// The verdict over the sun: the check or the cross, which plays it all again
/// when touched, and the points counting up. Confetti when all was right.
class ReviewScene extends StatelessWidget {
  final ReviewOutcome outcome;
  final bool wide;
  final int playId;
  final VoidCallback onReplay;

  const ReviewScene({super.key, required this.outcome, required this.wide, required this.playId, required this.onReplay});

  static const _confetti = [LuminaFaithDesignSystem.flameOuter, Colors.white, ...LuminaFaithDesignSystem.optionTones];

  @override
  Widget build(BuildContext context) {
    final ink = LuminaFaithDesignSystem.dawn(context).ink;
    final answer = outcome.answer;
    final passage = answer.passage;
    final title = context.tr(outcome.title).replaceAll('{n}', '${passage?.correctBlanks}').replaceAll('{total}', '${passage?.totalBlanks}');
    final note = context.tr(outcome.note).replaceAll('{bonus}', '${answer.bonusPoints}');

    return Stack(alignment: Alignment.center, children: [
      // Large text shrinks to the stage instead of leaving it.
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ReviewDisc(good: outcome.good, size: wide ? 107 : 74, playId: playId, onTap: onReplay),
          SizedBox(height: wide ? 14 : 9),
          Semantics(header: true, child: Text(title, style: GamePalette.title(wide ? 40 : 28, height: 1.15, color: ink))),
          SizedBox(height: wide ? 10 : 5),
          if (!answer.isPractice) ...[
            ChallengeCountUp(
              key: ValueKey(playId),
              value: answer.pointsAwarded,
              prefix: '+',
              suffix: ' pts',
              style: GamePalette.title(wide ? 52 : 36, height: 1.1, color: ink).copyWith(fontFeatures: GamePalette.tabular),
            ),
            SizedBox(height: wide ? 10 : 5),
          ],
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 340),
            child: Text(note, textAlign: TextAlign.center, style: GamePalette.text(wide ? 17 : 14, weight: FontWeight.w600, color: ink)),
          ),
        ]),
      ),
      if (outcome.perfect)
        Positioned.fill(
          child: ChallengeConfetti(
            key: ValueKey(playId),
            delay: const Duration(milliseconds: 420),
            colors: _confetti,
            child: const SizedBox.expand(),
          ),
        ),
    ]);
  }
}
