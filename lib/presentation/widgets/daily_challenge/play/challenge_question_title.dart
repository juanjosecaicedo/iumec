import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge.dart';
import '../adaptive/challenge_breakpoints.dart';
import '../challenge_labels.dart';

/// The question over the sunrise, with its number, difficulty and points.
class ChallengeQuestionTitle extends StatelessWidget {
  final DailyChallengeQuestion question;
  final bool isPractice;

  const ChallengeQuestionTitle({super.key, required this.question, required this.isPractice});

  @override
  Widget build(BuildContext context) {
    final dawn = LuminaFaithDesignSystem.dawn(context);
    final wide = ChallengeBreakpoints.isWide(MediaQuery.sizeOf(context).width);
    final q = question;
    final kicker = [
      if (isPractice) context.tr('Práctica'),
      q.total > 1 ? ChallengeLabels.questionOf(context, q.number, q.total) : context.tr('Pregunta de hoy'),
      ChallengeLabels.difficultyWithPoints(context, q.difficulty, q.points),
    ].join(' · ');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(children: [
        Text(kicker, textAlign: TextAlign.center, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: dawn.muted)),
        const SizedBox(height: 8),
        Semantics(
          header: true,
          child: Text(
            q.question ?? '',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: wide ? 36 : 24, height: 1.25, fontWeight: FontWeight.w800, color: dawn.ink),
          ),
        ),
      ]),
    );
  }
}
