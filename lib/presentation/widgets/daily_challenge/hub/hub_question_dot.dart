import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge.dart';
import '../../games/motion/game_animated.dart';
import '../../games/motion/game_move.dart';

/// A question of the day as a circle: a check in its own color when it was
/// right, a cross when it was not, beating when it is the one to answer.
class HubQuestionDot extends StatelessWidget {
  final DailyChallengeQuestion question;
  final int index;
  final bool selected;
  final VoidCallback onTap;

  const HubQuestionDot({super.key, required this.question, required this.index, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    final dawn = LuminaFaithDesignSystem.dawn(context);
    final answer = question.answer;
    const tones = LuminaFaithDesignSystem.optionTones;
    final (Color fill, Color ink) = answer != null
        ? (answer.isCorrect ? tones[index % tones.length] : c.wrong, Colors.white)
        : question.isCurrent
            ? (dawn.action, dawn.onAction)
            : (c.soft, c.muted);
    final state = answer == null
        ? (question.isCurrent ? 'Te toca esta' : 'Se abre al responder la anterior')
        : answer.isCorrect
            ? 'Acertaste'
            : 'Fallaste';

    return Semantics(
      button: true,
      selected: selected,
      onTap: onTap,
      label: '${context.tr('Pregunta {n}').replaceAll('{n}', '${question.number}')}. ${context.tr(state)}',
      excludeSemantics: true,
      child: Column(children: [
        GameAnimated(
          question.isCurrent ? GameMove.beat : GameMove.chip,
          play: question.isCurrent || selected,
          playId: selected,
          child: Material(
            color: fill,
            shape: CircleBorder(side: selected ? const BorderSide(color: GamePalette.star, width: 4) : BorderSide.none),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: SizedBox.square(
                dimension: 50,
                child: Center(
                  child: answer == null
                      ? Text('${question.number}', textScaler: TextScaler.noScaling, style: GamePalette.text(18, weight: FontWeight.w800, color: ink))
                      : Icon(answer.isCorrect ? Icons.check_rounded : Icons.close_rounded, size: 27, color: ink),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 3),
        Text(answer == null ? '' : '+${answer.pointsAwarded}', style: GamePalette.text(12, weight: FontWeight.w700, color: c.muted)),
      ]),
    );
  }
}
