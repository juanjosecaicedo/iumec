import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';
import 'challenge_league_emblem_painter.dart';

/// The emblem of a weekly-league division, by position (1 Semilla … 6
/// Corona), so it still fits when the church renames the divisions. One still
/// ahead ([locked]) is a white, dashed outline over the league's scene.
class ChallengeLeagueEmblem extends StatelessWidget {
  final int level;
  final double size;
  final bool locked;

  const ChallengeLeagueEmblem({super.key, required this.level, this.size = 40, this.locked = false});

  @override
  Widget build(BuildContext context) {
    final tone = LuminaFaithDesignSystem.leagueTone(level);
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size.square(size),
        painter: ChallengeLeagueEmblemPainter(
          level: level,
          ink: locked ? Colors.white.withValues(alpha: .5) : tone.ink,
          soft: locked ? Colors.transparent : tone.soft,
          accent: LuminaFaithDesignSystem.leagueGold,
          laurel: LuminaFaithDesignSystem.medalGoldLeaf,
          locked: locked,
        ),
      ),
    );
  }
}
