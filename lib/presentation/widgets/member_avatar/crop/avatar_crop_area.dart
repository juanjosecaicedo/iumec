import 'dart:math' as math;
import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import '../../../../core/utils/avatar_crop_math.dart';

/// The photo inside the square that becomes the avatar: drag to move it,
/// pinch, scroll or use the slider to zoom. The circle shows what others see.
class AvatarCropArea extends StatelessWidget {
  final Uint8List bytes;
  final Size? imageSize;
  final int turns;
  final TransformationController controller;
  final GlobalKey boundaryKey;
  final ValueChanged<double> onSide;

  const AvatarCropArea({
    super.key,
    required this.bytes,
    required this.imageSize,
    required this.turns,
    required this.controller,
    required this.boundaryKey,
    required this.onSide,
  });

  @override
  Widget build(BuildContext context) {
    final size = imageSize;
    if (size == null) return const Center(child: CircularProgressIndicator());
    return LayoutBuilder(
      builder: (context, c) {
        final side = (math.min(c.maxWidth, c.maxHeight) - 48).clamp(160.0, 480.0);
        WidgetsBinding.instance.addPostFrameCallback((_) => onSide(side));
        final cover = avatarCoverSize(size, turns, side);
        return Center(
          child: SizedBox.square(
            dimension: side,
            child: Stack(
              children: [
                Positioned.fill(
                  child: MouseRegion(
                    cursor: SystemMouseCursors.grab,
                    child: RepaintBoundary(
                      key: boundaryKey,
                      child: ClipRect(
                        child: InteractiveViewer(
                          transformationController: controller,
                          constrained: false,
                          minScale: 1,
                          maxScale: 4,
                          boundaryMargin: EdgeInsets.zero,
                          child: SizedBox.fromSize(
                            size: cover,
                            child: RotatedBox(quarterTurns: turns, child: Image.memory(bytes, fit: BoxFit.fill)),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _CircleMask()))),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Darkens the corners outside the circle and draws its edge.
class _CircleMask extends CustomPainter {
  const _CircleMask();

  @override
  void paint(Canvas canvas, Size size) {
    final square = Offset.zero & size;
    final circle = Path()..addOval(square.deflate(1));
    final corners = Path.combine(PathOperation.difference, Path()..addRect(square), circle);
    canvas.drawPath(corners, Paint()..color = Colors.black.withValues(alpha: 0.6));
    canvas.drawPath(circle, Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2);
  }

  @override
  bool shouldRepaint(_CircleMask oldDelegate) => false;
}
