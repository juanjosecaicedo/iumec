import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/course_assessment.dart';
import '../daily_challenge/motion/challenge_confetti.dart';
import '../daily_challenge/motion/challenge_count_up.dart';
import 'assessment_labels.dart';

/// Grade ring that fills up, the pass/fail message and confetti when passed.
class AssessmentScoreHeader extends StatelessWidget {
  final AssessmentResult result;

  const AssessmentScoreHeader({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final ok = result.passed;
    final color = ok ? cs.primary : cs.error;
    return Semantics(
      liveRegion: true,
      child: Column(
        children: [
          ChallengeConfetti(
            play: ok,
            child: SizedBox.square(
              dimension: 150,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: (result.score / 100).clamp(0, 1).toDouble()),
                    duration: const Duration(milliseconds: 1100),
                    curve: Curves.easeOutQuart,
                    builder: (context, v, _) => SizedBox.expand(
                      child: CircularProgressIndicator(
                        value: v,
                        strokeWidth: 12,
                        strokeCap: StrokeCap.round,
                        color: color,
                        backgroundColor: cs.surfaceContainer,
                      ),
                    ),
                  ),
                  ChallengeCountUp(
                    value: result.score.round(),
                    suffix: '%',
                    style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            ok ? context.tr('¡Aprobaste!') : context.tr('Aún no apruebas'),
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            '${AssessmentLabels.correctOf(context, result.correctCount, result.questionsCount)} · '
            '${AssessmentLabels.passWith(context, result.passingScore)}',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
