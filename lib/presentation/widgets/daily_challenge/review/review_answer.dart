import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge.dart';

/// An option as it ended in the game: green with a check, red with a cross.
class ReviewAnswer extends StatelessWidget {
  final String label;
  final DailyChallengeOption option;
  final bool right;

  const ReviewAnswer({super.key, required this.label, required this.option, required this.right});

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(color: right ? c.right : c.wrong, borderRadius: BorderRadius.circular(18)),
        child: Row(children: [
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
            child: Text(
              option.letter,
              textScaler: TextScaler.noScaling,
              style: GamePalette.text(17, weight: FontWeight.w800, color: GamePalette.inkOnWhite),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(context.tr(label), style: GamePalette.text(13, weight: FontWeight.w600, color: Colors.white)),
              Text(option.text, style: GamePalette.text(17, weight: FontWeight.w700, height: 23 / 17, color: Colors.white)),
            ]),
          ),
          const SizedBox(width: 12),
          Icon(
            right ? Icons.check_rounded : Icons.close_rounded,
            size: 26,
            color: Colors.white,
            semanticLabel: context.tr(right ? 'Acertaste' : 'Fallaste'),
          ),
        ]),
      ),
    );
  }
}
