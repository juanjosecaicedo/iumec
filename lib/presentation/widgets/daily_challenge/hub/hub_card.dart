import 'package:material_ui/material_ui.dart';
import '../../../../core/game_audio/game_sound.dart';
import '../../games/game_feel.dart';

/// One part of the challenge in the hub, filled with the color of its screen,
/// which it opens.
class HubCard extends StatelessWidget {
  final Color color;
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;

  const HubCard({super.key, required this.color, required this.child, this.onTap, this.padding = const EdgeInsets.all(16)});

  @override
  Widget build(BuildContext context) {
    final open = onTap;
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: open == null
            ? null
            : () {
                GameFeel.play(GameSound.tap);
                open();
              },
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
