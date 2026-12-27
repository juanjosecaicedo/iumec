import 'package:material_ui/material_ui.dart';
import '../../../../core/game_audio/game_sound.dart';
import '../../../../design_system.dart';
import '../../games/game_feel.dart';

/// One of two options with its picture; filled with [tone] when chosen.
class FriendChoiceCard extends StatelessWidget {
  final Widget Function(Color ink) picture;
  final String title;
  final String subtitle;
  final Color tone;
  final bool selected;
  final VoidCallback? onTap;

  const FriendChoiceCard({super.key, required this.picture, required this.title, required this.subtitle, required this.tone, required this.selected, this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    final ink = selected ? Colors.white : c.ink;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      enabled: onTap != null,
      child: Opacity(
        opacity: onTap == null ? .5 : 1,
        child: Material(
          color: selected ? tone : c.soft,
          borderRadius: BorderRadius.circular(20),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap == null
                ? null
                : () {
                    GameFeel.solo(GameSound.tap);
                    onTap!();
                  },
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                SizedBox(height: 40, child: Align(alignment: Alignment.centerLeft, child: picture(ink))),
                const SizedBox(height: 5),
                Text(title, style: GamePalette.text(16, weight: FontWeight.w700, height: 20 / 16, color: ink)),
                const SizedBox(height: 5),
                Text(subtitle, style: GamePalette.text(13, height: 18 / 13, color: ink)),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// Two cards side by side, as tall as the tallest.
class FriendChoicePair extends StatelessWidget {
  final Widget first;
  final Widget second;

  const FriendChoicePair(this.first, this.second, {super.key});

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(child: first),
          const SizedBox(width: 10),
          Expanded(child: second),
        ]),
      );
}
