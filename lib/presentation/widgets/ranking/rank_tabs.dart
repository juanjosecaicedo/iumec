import 'package:material_ui/material_ui.dart';
import '../../../core/game_audio/game_sound.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../games/game_feel.dart';
import 'rank_skin.dart';

/// The periods of a ranking, as one block over the stage.
class RankTabs extends StatelessWidget {
  final RankSkin skin;
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelect;

  const RankTabs({super.key, required this.skin, required this.labels, required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(color: skin.chrome(context), borderRadius: BorderRadius.circular(16)),
        child: Material(
          type: MaterialType.transparency,
          child: Row(children: [
            for (final (i, label) in labels.indexed) ...[
              if (i > 0) const SizedBox(width: 4),
              Expanded(
                child: Semantics(
                  selected: i == selected,
                  button: true,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      GameFeel.solo(GameSound.tap);
                      if (i != selected) onSelect(i);
                    },
                    // 48 to touch, 40 to see.
                    child: Container(
                      height: 40,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: i == selected ? skin.tabOn : Colors.transparent, borderRadius: BorderRadius.circular(12)),
                      child: Text(
                        context.tr(label),
                        maxLines: 1,
                        style: GamePalette.text(14, weight: FontWeight.w700, color: i == selected ? skin.tabOnInk : skin.ink(context)),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ]),
        ),
      );
}
