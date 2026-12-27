import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';
import '../../games/game_sound_button.dart';
import '../../games/stage/game_stage_bar.dart';

/// The top of the two steps to create a challenge, with how far along it is.
class FriendStepBar extends StatelessWidget {
  final int step;
  final String title;
  final String kicker;

  const FriendStepBar({super.key, required this.step, required this.title, required this.kicker});

  @override
  Widget build(BuildContext context) => Column(mainAxisSize: MainAxisSize.min, children: [
        GameStageBar(title: title, kicker: kicker, actions: const [GameSoundButton(color: Colors.white)]),
        const SizedBox(height: 2),
        ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.only(left: 54, right: 12),
            child: Row(children: [
              for (var i = 1; i <= 2; i++) ...[
                if (i > 1) const SizedBox(width: 6),
                Expanded(
                  child: Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: i <= step ? GamePalette.goldLight : Colors.white.withValues(alpha: .3),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
              ],
            ]),
          ),
        ),
      ]);
}
