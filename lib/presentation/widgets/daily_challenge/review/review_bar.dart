import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge.dart';
import '../../games/game_sound_button.dart';
import '../../games/stage/game_round_button.dart';
import '../challenge_labels.dart';

/// Over the verdict: close, which question it was and the sound.
class ReviewBar extends StatelessWidget {
  final DailyChallengeQuestion question;

  const ReviewBar({super.key, required this.question});

  @override
  Widget build(BuildContext context) {
    final dawn = LuminaFaithDesignSystem.dawn(context);
    final label = [
      if (question.total > 1) ChallengeLabels.questionOf(context, question.number, question.total),
      ChallengeLabels.difficulty(context, question.difficulty),
    ].join(' · ');
    return SizedBox(
      height: 44,
      child: Row(children: [
        GameRoundButton(
          icon: Icons.close_rounded,
          tooltip: context.tr('Cerrar'),
          color: dawn.ink,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(label, style: GamePalette.text(13, weight: FontWeight.w700, color: dawn.muted)),
          ),
        ),
        SizedBox.square(dimension: 44, child: GameSoundButton(color: dawn.ink)),
      ]),
    );
  }
}
