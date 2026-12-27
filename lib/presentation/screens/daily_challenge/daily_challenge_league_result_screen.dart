import 'dart:async';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/daily_challenge_league.dart';
import '../../widgets/daily_challenge/league/league_outcome_bar.dart';
import '../../widgets/daily_challenge/league/league_outcome_body.dart';
import '../../widgets/daily_challenge/motion/challenge_motion.dart';
import '../../widgets/games/game_feel.dart';
import '../../widgets/games/stage/game_button.dart';

/// Last week's league: the screen turns from the color of the old division
/// to the new one. Only moving up has confetti and sound.
class DailyChallengeLeagueResultScreen extends StatefulWidget {
  final ChallengeLeagueOutcome outcome;

  const DailyChallengeLeagueResultScreen({super.key, required this.outcome});

  @override
  State<DailyChallengeLeagueResultScreen> createState() => _LeagueResultScreenState();
}

class _LeagueResultScreenState extends State<DailyChallengeLeagueResultScreen> {
  final List<Timer> _timers = [];
  bool _started = false;
  bool _party = false;

  void _later(int ms, VoidCallback run) => _timers.add(Timer(Duration(milliseconds: ms), run));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_timers.isNotEmpty || _started) return;
    if (ChallengeMotion.reduced(context)) {
      _started = true;
      return;
    }
    _later(500, () => setState(() => _started = true));
    if (widget.outcome.result != 'promoted') return;
    _later(1350, () {
      GameFeel.victory();
      setState(() => _party = true);
    });
  }

  @override
  void dispose() {
    for (final timer in _timers) {
      timer.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final o = widget.outcome;
    final from = o.fromLevel ?? o.toLevel ?? 3, to = o.toLevel ?? 3;
    void close() => Navigator.of(context).pop();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: AnimatedContainer(
          duration: ChallengeMotion.of(context, const Duration(milliseconds: 600)),
          color: GamePalette.leagueScene(_started ? to : from).sky,
          child: ClipRect(child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(children: [
                  LeagueOutcomeBar(outcome: o, onClose: close),
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        clipBehavior: Clip.none,
                        padding: const EdgeInsets.all(24),
                        child: LeagueOutcomeBody(outcome: o, started: _started, party: _party),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                    child: GameButton(label: context.tr('Continuar'), color: Colors.white, textColor: GamePalette.inkOnWhite, height: 58, radius: 18, fontSize: 17, weight: FontWeight.w800, onPressed: close),
                  ),
                ]),
              ),
            ),
          )),
        ),
      ),
    );
  }
}
