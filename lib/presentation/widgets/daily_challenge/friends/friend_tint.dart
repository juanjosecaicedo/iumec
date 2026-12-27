import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';
import '../motion/challenge_motion.dart';

/// Turns smoothly to the color of [cover] when another is picked.
class FriendTint extends StatelessWidget {
  final String cover;
  final Widget Function(Color tone) builder;

  const FriendTint({super.key, required this.cover, required this.builder});

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<Color?>(
        tween: ColorTween(end: LuminaFaithDesignSystem.friendCover(cover)),
        duration: ChallengeMotion.of(context, const Duration(milliseconds: 350)),
        builder: (context, color, _) => builder(color ?? LuminaFaithDesignSystem.friendCover(cover)),
      );
}
