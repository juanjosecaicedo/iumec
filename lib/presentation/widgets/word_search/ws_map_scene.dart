import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import 'ws_map_scenery_painter.dart';

/// The landscape the levels sit on: full width, at least [minHeight] tall,
/// with its content ([children], centred at most [maxWidth] wide) resting
/// on the hills at the bottom.
class WsMapScene extends StatelessWidget {
  final List<Widget> children;
  final double minHeight;
  final double maxWidth;

  const WsMapScene({super.key, required this.children, required this.minHeight, this.maxWidth = 640});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: WsMapSceneryPainter(LuminaFaithDesignSystem.mapScene(context)),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 40),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
