import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge_league.dart';
import '../../games/motion/game_animated.dart';
import '../../games/motion/game_move.dart';
import '../../games/stage/game_figures.dart';
import '../../ranking/rank_row.dart';
import '../celebration/celebration_rays.dart';
import '../motion/challenge_confetti.dart';
import 'league_climb.dart';
import 'league_outcome_words.dart';

/// The emblem, the headline and last week's numbers.
class LeagueOutcomeBody extends StatelessWidget {
  final ChallengeLeagueOutcome outcome;

  /// The scene has already turned to the new division.
  final bool started;

  /// The new emblem has landed.
  final bool party;

  const LeagueOutcomeBody({super.key, required this.outcome, required this.started, required this.party});

  static const _confetti = [GamePalette.gold, LuminaFaithDesignSystem.flameOuter, GamePalette.mint, Colors.white];

  @override
  Widget build(BuildContext context) {
    final up = outcome.result == 'promoted';
    final from = outcome.fromLevel, to = outcome.toLevel;
    final (title, text) = leagueOutcomeWords(outcome.result);
    String fill(String s) => context.tr(s).replaceAll('{name}', outcome.toDivision).replaceAll('{pos}', '${outcome.position ?? '-'}');
    final dark = Colors.black.withValues(alpha: .24);

    return Column(mainAxisSize: MainAxisSize.min, children: [
      SizedBox(
        height: 260,
        child: Stack(alignment: Alignment.center, clipBehavior: Clip.none, children: [
          if (up && started) const Positioned(left: -400, right: -400, top: -210, bottom: -210, child: OverflowBox(maxWidth: 680, maxHeight: 680, child: CelebrationRays())),
          // Older servers do not say the levels.
          if (from != null && to != null) LeagueClimb(from: from, to: to, result: outcome.result, started: started),
          if (party) const Positioned.fill(child: ChallengeConfetti(delay: Duration.zero, colors: _confetti, child: SizedBox.expand())),
        ]),
      ),
      const SizedBox(height: 12),
      GameAnimated(
        GameMove.pop,
        play: party,
        playId: party,
        child: Text(fill(title), textAlign: TextAlign.center, style: GamePalette.title(32, height: 38 / 32, color: Colors.white)),
      ),
      const SizedBox(height: 12),
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: Text(fill(text), textAlign: TextAlign.center, style: GamePalette.text(16, height: 1.5, color: Colors.white)),
      ),
      const SizedBox(height: 20),
      GameFigures([
        (color: dark, value: outcome.position == null ? '–' : '${outcome.position}.º', label: context.tr('Puesto')),
        (color: dark, value: rankFigure(outcome.points), label: context.tr('Puntos')),
        (color: dark, value: '${outcome.daysAnswered}/7', label: context.tr('Días')),
      ]),
    ]);
  }
}
