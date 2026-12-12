import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';

/// [earned] filled stars out of [total]: won ones in the star yellow.
class WsStars extends StatelessWidget {
  final int earned;
  final int total;
  final double size;

  const WsStars({super.key, required this.earned, this.total = 3, this.size = 14});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < total; i++)
          Icon(
            i < earned ? Icons.star_rounded : Icons.star_border_rounded,
            size: size,
            color: i < earned ? LuminaFaithDesignSystem.starYellow : cs.outline,
          ),
      ],
    );
  }
}
