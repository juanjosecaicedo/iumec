import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge_summary.dart';
import '../motion/challenge_motion.dart';

/// One segment per question of the day, filled as they are answered.
class HubDaySegments extends StatelessWidget {
  final DailyChallengeToday today;

  const HubDaySegments({super.key, required this.today});

  @override
  Widget build(BuildContext context) {
    final dawn = LuminaFaithDesignSystem.dawn(context);
    return Semantics(
      label: context
          .tr('{done} de {total} completadas')
          .replaceAll('{done}', '${today.answeredCount}')
          .replaceAll('{total}', '${today.questions.length}'),
      child: Row(children: [
        for (final (i, q) in today.questions.indexed) ...[
          if (i > 0) const SizedBox(width: 4),
          Expanded(
            child: AnimatedContainer(
              duration: ChallengeMotion.of(context, ChallengeMotion.normal),
              height: 8,
              decoration: BoxDecoration(color: q.isAnswered ? dawn.ink : dawn.track, borderRadius: BorderRadius.circular(99)),
            ),
          ),
        ],
      ]),
    );
  }
}
