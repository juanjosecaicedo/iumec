import 'package:material_ui/material_ui.dart';
import '../../../../core/game_audio/game_sound.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../games/game_feel.dart';

/// Two or more tabs in a soft track; the chosen one in [tone].
class FriendSegments extends StatelessWidget {
  final Color tone;
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelect;

  const FriendSegments({super.key, required this.tone, required this.labels, required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: c.soft, borderRadius: BorderRadius.circular(17)),
      child: Row(children: [
        for (final (i, label) in labels.indexed) ...[
          if (i > 0) const SizedBox(width: 4),
          Expanded(
            child: Semantics(
              selected: i == selected,
              child: TextButton(
                onPressed: () {
                  GameFeel.solo(GameSound.tap);
                  onSelect(i);
                },
                style: TextButton.styleFrom(
                  minimumSize: const Size.fromHeight(44),
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  backgroundColor: i == selected ? tone : Colors.transparent,
                  foregroundColor: i == selected ? Colors.white : c.ink,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
                  textStyle: GamePalette.text(15, weight: FontWeight.w700),
                ),
                child: FittedBox(fit: BoxFit.scaleDown, child: Text(context.tr(label))),
              ),
            ),
          ),
        ],
      ]),
    );
  }
}
