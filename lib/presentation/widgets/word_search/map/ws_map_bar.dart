import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../screens/word_search/word_search_routes.dart';
import '../../games/game_sound_button.dart';
import '../../games/motion/game_animated.dart';
import '../../games/motion/game_move.dart';
import '../../games/stage/game_round_button.dart';
import '../../games/stage/game_stage_bar.dart';
import '../../ranking/rank_pill.dart';
import '../../ranking/rank_row.dart';
import '../../ranking/rank_skin.dart';

/// The top of the map: back, the member's stars, the ranking and the sound.
class WsMapBar extends StatelessWidget {
  final int stars;

  const WsMapBar({super.key, required this.stars});

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    return GameStageBar(title: 'Sopa bíblica', titleSize: 18, color: c.ink, buttonColor: c.card, actions: [
      GameAnimated(
        GameMove.chip,
        playId: stars,
        child: RankPill(
          skin: RankSkin.words,
          icon: const Icon(Icons.star_rounded, size: 19, color: GamePalette.star),
          value: rankFigure(stars),
          label: context.tr('{n} estrellas').replaceAll('{n}', '$stars'),
        ),
      ),
      GameRoundButton(
        icon: Icons.emoji_events_outlined,
        tooltip: context.tr('Posiciones'),
        color: c.ink,
        background: c.card,
        onPressed: () => openWordSearchRanking(context),
      ),
      Container(
        width: 44,
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: c.card, shape: BoxShape.circle),
        child: GameSoundButton(color: c.ink),
      ),
    ]);
  }
}
