import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import 'challenge_league_emblem_painter.dart';

/// How an emblem shows: a division reached, the member's own, or one still
/// ahead (grey).
enum LeagueEmblemState { reached, current, locked }

/// The emblem of a weekly-league division, by position (1 Semilla … 6
/// Corona), so it still fits when the church renames the divisions.
class ChallengeLeagueEmblem extends StatelessWidget {
  final int level;
  final double size;
  final LeagueEmblemState state;

  /// Read out by screen readers; null when the name is already next to it.
  final String? name;

  const ChallengeLeagueEmblem({super.key, required this.level, this.size = 40, this.state = LeagueEmblemState.reached, this.name});

  /// The state of division [level] for a member in division [current].
  static LeagueEmblemState stateFor(int level, int current) => level == current
      ? LeagueEmblemState.current
      : level < current
          ? LeagueEmblemState.reached
          : LeagueEmblemState.locked;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final locked = state == LeagueEmblemState.locked;
    final tone = LuminaFaithDesignSystem.leagueTone(level);

    final emblem = CustomPaint(
      size: Size.square(size),
      painter: ChallengeLeagueEmblemPainter(
        level: level,
        ink: locked ? cs.outline : tone.ink,
        soft: locked ? cs.surfaceContainer : tone.soft,
        accent: LuminaFaithDesignSystem.leagueGold,
        locked: locked,
        current: state == LeagueEmblemState.current,
      ),
    );
    if (name == null) return ExcludeSemantics(child: emblem);
    return Semantics(label: context.tr('Liga {name}').replaceAll('{name}', name!), image: true, child: emblem);
  }
}
