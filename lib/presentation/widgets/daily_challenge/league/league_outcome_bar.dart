import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge_league.dart';
import '../../games/game_sound_button.dart';
import '../../games/stage/game_round_button.dart';
import '../challenge_labels.dart';

/// Close, the week it was and the sound.
class LeagueOutcomeBar extends StatelessWidget {
  final ChallengeLeagueOutcome outcome;
  final VoidCallback onClose;

  const LeagueOutcomeBar({super.key, required this.outcome, required this.onClose});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(8, 10, 8, 0),
        child: Row(children: [
          GameRoundButton(icon: Icons.close_rounded, tooltip: context.tr('Cerrar'), color: Colors.white, onPressed: onClose),
          Expanded(
            child: Text(
              ChallengeLabels.span(context, outcome.weekStart, outcome.weekEnd),
              textAlign: TextAlign.center,
              style: GamePalette.text(14, weight: FontWeight.w700, color: Colors.white),
            ),
          ),
          const SizedBox.square(dimension: 44, child: GameSoundButton(color: Colors.white)),
        ]),
      );
}
