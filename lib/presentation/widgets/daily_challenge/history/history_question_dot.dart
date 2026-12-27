import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge.dart';
import '../game/challenge_dashed_ring.dart';

/// Right in the tone of its place and wrong in red, as in the hub; practiced,
/// only its ring; not answered, its number inside a dashed ring.
class HistoryQuestionDot extends StatelessWidget {
  final DailyChallengeAnswer? answer;
  final int index;

  const HistoryQuestionDot({super.key, required this.answer, required this.index});

  static const double _size = 40;

  @override
  Widget build(BuildContext context) => SizedBox.square(dimension: _size, child: _dot(context, GamePalette.of(context)));

  Widget _dot(BuildContext context, GameColors c) {
    final a = answer;
    if (a == null) {
      return ChallengeDashedRing(
        color: c.muted,
        width: 2,
        child: Center(
          child: Text('${index + 1}', textScaler: TextScaler.noScaling, style: GamePalette.text(16, weight: FontWeight.w800, color: c.ink)),
        ),
      );
    }
    const tones = LuminaFaithDesignSystem.optionTones;
    final tone = a.isCorrect ? (a.isPractice ? c.right : tones[index % tones.length]) : c.wrong;
    final ink = a.isPractice ? (a.isCorrect ? c.accent : c.wrong) : Colors.white;
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: a.isPractice ? null : tone,
        border: a.isPractice ? Border.all(color: tone, width: 3) : null,
      ),
      child: Icon(a.isCorrect ? Icons.check_rounded : Icons.close_rounded, size: 23, color: ink, semanticLabel: a.isPractice ? null : context.tr(a.isCorrect ? 'Acertaste' : 'Fallaste')),
    );
  }
}
