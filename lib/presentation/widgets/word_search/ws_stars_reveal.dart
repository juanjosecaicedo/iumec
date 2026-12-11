import 'package:material_ui/material_ui.dart';
import '../daily_challenge/motion/challenge_confetti.dart';
import 'ws_star_pop.dart';

/// The result's stars, appearing one after another: the middle one larger and
/// a little higher, as in the design. Three stars end in confetti.
class WsStarsReveal extends StatelessWidget {
  final int earned;

  const WsStarsReveal({super.key, required this.earned});

  static const _gap = Duration(milliseconds: 380);
  static const _first = Duration(milliseconds: 250);

  @override
  Widget build(BuildContext context) {
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < 3; i++)
          Padding(
            padding: EdgeInsets.only(bottom: i == 1 ? 10 : 0, left: 4, right: 4),
            child: WsStarPop(earned: i < earned, size: i == 1 ? 60 : 46, delay: _first + _gap * i),
          ),
      ],
    );

    return Semantics(
      label: '$earned / 3',
      child: earned == 3 ? ChallengeConfetti(delay: _first + _gap * 3, child: row) : row,
    );
  }
}
