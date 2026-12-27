import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../../../../core/game_audio/game_sound.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge_progress.dart';
import '../../games/game_feel.dart';
import '../../games/motion/game_animated.dart';
import '../../games/motion/game_move.dart';
import '../motion/challenge_motion.dart';
import '../play/challenge_flame.dart';

/// The days in a row over the campfire. If the member already answered today
/// the flame grows and the day is added before their eyes; touching the
/// flame stirs it.
class StreakScene extends StatefulWidget {
  final ChallengeStreakInfo streak;

  const StreakScene({super.key, required this.streak});

  @override
  State<StreakScene> createState() => _StreakSceneState();
}

class _StreakSceneState extends State<StreakScene> {
  Timer? _wait;
  bool _grown = false;
  int _stirred = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_wait != null || _grown) return;
    if (ChallengeMotion.reduced(context)) {
      _grown = true;
      return;
    }
    _wait = Timer(const Duration(milliseconds: 900), () => setState(() => _grown = true));
  }

  @override
  void dispose() {
    _wait?.cancel();
    super.dispose();
  }

  void _stir() {
    GameFeel.play(GameSound.flame);
    GameFeel.strong();
    setState(() => _stirred++);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.streak;
    final lit = s.current > 0;
    final days = s.answeredToday && !_grown && lit ? s.current - 1 : s.current;
    String count(String one, String many, int n) => context.tr(n == 1 ? one : many).replaceAll('{n}', '$n');

    return Align(
      alignment: Alignment.bottomCenter,
      child: SizedBox(
        height: 312,
        child: Stack(alignment: Alignment.topCenter, children: [
          Column(children: [
            Text(count('1 día', '{n} días', days), style: GamePalette.title(40, height: 46 / 40, color: Colors.white)),
            Text(count('Tu mejor racha: 1 día', 'Tu mejor racha: {n} días', s.best), style: GamePalette.text(14, color: Colors.white)),
          ]),
          Positioned(
            // Its base rests on the logs, 63 above the edge of the stage.
            bottom: 63 - 24,
            child: Semantics(
              button: true,
              label: context.tr('Avivar la llama'),
              child: GestureDetector(
                onTap: _stir,
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GameAnimated(
                    GameMove.flare,
                    playId: _stirred,
                    play: _stirred > 0,
                    child: AnimatedScale(
                      scale: _grown ? 1 : .78,
                      alignment: const Alignment(0, .92),
                      duration: ChallengeMotion.of(context, const Duration(milliseconds: 700)),
                      curve: const Cubic(.3, 1.7, .5, 1),
                      child: ChallengeFlame(size: 175, lit: lit),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
