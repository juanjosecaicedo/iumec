import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';
import '../../podium/podium_laurel_painter.dart';

/// A small golden laurel, already grown, around [child].
class HubLaurel extends StatelessWidget {
  final Widget child;

  const HubLaurel({super.key, required this.child});

  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: PodiumLaurelPainter(
          rank: 1,
          color: LuminaFaithDesignSystem.medalGold,
          leafColor: LuminaFaithDesignSystem.medalGoldLeaf,
          progress: kAlwaysCompleteAnimation,
          stars: false,
        ),
        child: SizedBox.square(dimension: 62, child: Center(child: child)),
      );
}
