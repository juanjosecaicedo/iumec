import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../games/motion/game_animated.dart';
import '../../games/motion/game_move.dart';
import 'challenge_league_emblem.dart';
import 'league_trail_painter.dart';

/// The divisions as a trail that climbs: the ones walked in color, the
/// member's larger, and the ones ahead as outlines. Touching one tells about it.
class LeagueTrail extends StatelessWidget {
  final List<String> divisions;
  final int current;
  final double width;
  final double scale;
  final ValueChanged<int> onPick;

  const LeagueTrail({super.key, required this.divisions, required this.current, required this.width, required this.scale, required this.onPick});

  /// Where each division is, from the first at the lower left.
  List<Offset> get _points {
    final n = divisions.length;
    return [for (var i = 0; i < n; i++) Offset(30.0 + (n < 2 ? 0.0 : i * (width - 60) / (n - 1)), (142.0 - i * 20) * scale)];
  }

  @override
  Widget build(BuildContext context) {
    final points = _points;
    return SizedBox(
      width: width,
      height: 176 * scale,
      child: CustomPaint(
        painter: LeagueTrailPainter(points, current),
        child: Stack(clipBehavior: Clip.none, children: [
          for (final (i, at) in points.indexed) _node(context, i + 1, at),
        ]),
      ),
    );
  }

  Widget _node(BuildContext context, int level, Offset at) {
    final mine = level == current;
    final size = (mine ? 78 : 40) * scale;
    // Small ones are still easy to touch.
    final reach = size < 44 ? 44.0 : size;
    final emblem = ChallengeLeagueEmblem(level: level, size: size, locked: level > current);
    return Positioned(
      left: at.dx - reach / 2,
      top: at.dy - reach / 2,
      child: Semantics(
        button: true,
        selected: mine,
        label: context.tr('Liga {name}').replaceAll('{name}', divisions[level - 1]),
        child: Material(
          color: level > current ? GamePalette.leagueScene(current).sky : Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => onPick(level),
            child: SizedBox.square(
              dimension: reach,
              child: Center(child: mine ? GameAnimated(GameMove.pop, child: emblem) : emblem),
            ),
          ),
        ),
      ),
    );
  }
}
