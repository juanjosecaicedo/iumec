import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../../../core/game_audio/game_sound.dart';
import '../../../design_system.dart';
import '../daily_challenge/motion/challenge_confetti.dart';
import '../daily_challenge/motion/challenge_motion.dart';
import '../games/game_feel.dart';
import 'ws_star_pop.dart';

/// The result's stars, appearing one after another: the middle one larger and
/// a little higher, as in the design. After them comes the victory sound, and
/// three stars end in confetti.
class WsStarsReveal extends StatefulWidget {
  final int earned;

  const WsStarsReveal({super.key, required this.earned});

  @override
  State<WsStarsReveal> createState() => _WsStarsRevealState();
}

class _WsStarsRevealState extends State<WsStarsReveal> {
  static const _gap = Duration(milliseconds: 380);
  static const _first = Duration(milliseconds: 250);
  Timer? _victory;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final wait = ChallengeMotion.of(context, _first + _gap * widget.earned);
    _victory ??= Timer(wait, () => GameFeel.play(GameSound.victory));
  }

  @override
  void dispose() {
    _victory?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < 3; i++)
          Padding(
            padding: EdgeInsets.only(bottom: i == 1 ? 10 : 0, left: 4, right: 4),
            child: WsStarPop(earned: i < widget.earned, size: i == 1 ? 72 : 54, delay: _first + _gap * i, index: i),
          ),
      ],
    );

    return Semantics(
      label: '${widget.earned} / 3',
      child: widget.earned == 3
          ? ChallengeConfetti(delay: _first + _gap * 3, colors: LuminaFaithDesignSystem.wordTones, child: row)
          : row,
    );
  }
}
