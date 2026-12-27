import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../games/motion/game_animated.dart';
import '../games/motion/game_move.dart';
import '../podium/podium_laurel_avatar.dart';
import 'rank_models.dart';
import 'rank_podium_top.dart';
import 'rank_row.dart';
import 'rank_skin.dart';

/// One place of the podium: the laurel with the name and what they won, over
/// a step that comes out of the floor.
class RankPodiumStep extends StatelessWidget {
  final int rank;
  final RankEntry? entry;
  final RankSkin skin;
  final Object playId;
  final double scale;
  final PodiumDress? dress;

  const RankPodiumStep({super.key, required this.rank, required this.entry, required this.skin, required this.playId, required this.scale, this.dress});

  int get _wait => switch (rank) { 1 => 600, 2 => 350, _ => 100 };

  @override
  Widget build(BuildContext context) {
    final e = entry;
    final height = switch (rank) { 1 => 92.0, 2 => 66.0, _ => 46.0 } * scale * (dress == null ? 1 : .8);
    return Column(mainAxisSize: MainAxisSize.min, children: [
      if (e != null)
        GameAnimated(GameMove.pop, delay: Duration(milliseconds: _wait + 300), playId: playId, child: _person(context, e)),
      const SizedBox(height: 6),
      ClipRect(
        child: GameAnimated(
          GameMove.rise,
          delay: Duration(milliseconds: _wait),
          playId: playId,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            RankPodiumTop(rank: rank, height: 11 * scale),
            Container(
              height: height,
              width: double.infinity,
              color: rank == 1 ? dress?.front ?? skin.front : dress?.side ?? skin.side,
              alignment: Alignment.center,
              padding: const EdgeInsets.only(bottom: 14),
              child: Text('$rank', textScaler: TextScaler.noScaling, style: GamePalette.title((rank == 1 ? 38 : 28) * scale, height: 1, color: Colors.white)),
            ),
          ]),
        ),
      ),
    ]);
  }

  Widget _person(BuildContext context, RankEntry e) {
    final name = e.isMe ? context.tr('Tú') : e.name;
    final figure = rankFigure(e.value);
    return Column(mainAxisSize: MainAxisSize.min, children: [
      PodiumLaurelAvatar(key: ValueKey((playId, e.name)), rank: rank, name: e.name, initials: e.initials, url: e.url, size: (rank == 1 ? 58 : 48) * scale, onScene: true),
      _pill(
        context,
        Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: GamePalette.text(scale > 1 ? 16 : 14, weight: FontWeight.w700, color: skin.ink(context))),
      ),
      const SizedBox(height: 2),
      _pill(
        context,
        skin.isWords
            ? Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.star_rounded, size: 16, color: GamePalette.star),
                const SizedBox(width: 3),
                Text(figure, style: GamePalette.text(13, weight: FontWeight.w700, color: skin.ink(context))),
              ])
            : Text('$figure ${context.tr('pts')}', style: GamePalette.text(13, weight: FontWeight.w700, color: GamePalette.goldPale)),
      ),
    ]);
  }

  /// Over the hills the names need something behind them.
  Widget _pill(BuildContext context, Widget child) => skin.isWords
      ? Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
          decoration: BoxDecoration(color: GamePalette.of(context).card, borderRadius: BorderRadius.circular(99)),
          child: child,
        )
      : Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: child);
}
