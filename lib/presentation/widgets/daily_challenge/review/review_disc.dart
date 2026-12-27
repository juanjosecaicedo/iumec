import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../games/motion/game_animated.dart';
import '../../games/motion/game_move.dart';

/// The check that pops or the cross that shakes. Touching it plays the
/// verdict again.
class ReviewDisc extends StatelessWidget {
  final bool good;
  final double size;
  final int playId;
  final VoidCallback onTap;

  const ReviewDisc({super.key, required this.good, required this.size, required this.playId, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    return GameAnimated(
      good ? GameMove.pop : GameMove.shake,
      playId: playId,
      child: Tooltip(
        message: context.tr('Repetir la animación'),
        child: Material(
          color: good ? c.right : c.wrong,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox.square(
              dimension: size,
              child: Icon(good ? Icons.check_rounded : Icons.close_rounded, size: size * .62, color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}
