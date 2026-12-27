import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';
import '../play/challenge_sun.dart';

/// A small sunrise: the higher the sun, the more that day was right.
class HistoryDaySun extends StatelessWidget {
  final double share;

  const HistoryDaySun({super.key, required this.share});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: ColoredBox(
            color: LuminaFaithDesignSystem.dawn(context).sky,
            child: SizedBox.square(
              dimension: 54,
              child: Stack(children: [
                Positioned(left: 2, top: 2 + 50 * .78 * (1 - share), child: const ChallengeSun(size: 50, still: true)),
              ]),
            ),
          ),
        ),
      );
}
