import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge.dart';
import '../adaptive/challenge_breakpoints.dart';
import '../challenge_labels.dart';

/// Over the sunrise: which question it is, what to do and the reference.
class PassageTitle extends StatelessWidget {
  final DailyChallengeQuestion question;
  final bool isPractice;

  const PassageTitle({super.key, required this.question, required this.isPractice});

  @override
  Widget build(BuildContext context) {
    final dawn = LuminaFaithDesignSystem.dawn(context);
    final wide = ChallengeBreakpoints.isWide(MediaQuery.sizeOf(context).width);
    final q = question;
    final instruction = q.question?.trim() ?? '';
    final reference = q.passage?.reference ?? '';
    final kicker = [
      if (isPractice) context.tr('Práctica'),
      q.total > 1 ? ChallengeLabels.questionOf(context, q.number, q.total) : context.tr('Pregunta de hoy'),
      ChallengeLabels.difficulty(context, q.difficulty),
      context.tr('hasta {n} pts').replaceAll('{n}', '${q.points}'),
    ].join(' · ');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Column(children: [
        Text(kicker, textAlign: TextAlign.center, style: GamePalette.text(13, weight: FontWeight.w700, color: dawn.muted)),
        const SizedBox(height: 4),
        Semantics(
          header: true,
          child: Text(
            instruction.isEmpty ? context.tr('Completa el pasaje') : instruction,
            textAlign: TextAlign.center,
            style: GamePalette.title(wide ? 40 : 25, height: 1.2, color: dawn.ink),
          ),
        ),
        if (reference.isNotEmpty) Text(reference, textAlign: TextAlign.center, style: GamePalette.text(wide ? 18 : 15, weight: FontWeight.w600, color: dawn.ink)),
      ]),
    );
  }
}
