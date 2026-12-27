import 'package:material_ui/material_ui.dart';
import '../../../../core/game_audio/game_sound.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../games/game_feel.dart';
import 'friend_cover.dart';

/// The six covers in a row; the chosen one gets a gold ring.
class FriendCoverPicker extends StatelessWidget {
  static const covers = ['flame', 'star', 'bible', 'crown', 'mountain', 'leaf'];
  static const _names = {'flame': 'Llama', 'star': 'Estrella', 'bible': 'Biblia', 'crown': 'Corona', 'mountain': 'Montaña', 'leaf': 'Hoja'};

  final String value;
  final ValueChanged<String> onChanged;

  const FriendCoverPicker({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) => Row(children: [
        for (final (i, cover) in covers.indexed) ...[
          if (i > 0) const SizedBox(width: 7),
          Expanded(child: AspectRatio(aspectRatio: 1, child: _cover(context, i, cover))),
        ],
      ]);

  Widget _cover(BuildContext context, int i, String cover) => Semantics(
        button: true,
        selected: cover == value,
        label: '${context.tr('Portada')} ${context.tr(_names[cover]!)}',
        child: Material(
          color: LuminaFaithDesignSystem.friendCover(cover),
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: cover == value ? const BorderSide(color: GamePalette.star, width: 4) : BorderSide.none,
          ),
          child: InkWell(
            onTap: () {
              GameFeel.solo(GameSound.letter, step: i);
              GameFeel.tick();
              onChanged(cover);
            },
            child: Center(child: FriendCoverIcon(cover: cover, size: 26)),
          ),
        ),
      );
}
