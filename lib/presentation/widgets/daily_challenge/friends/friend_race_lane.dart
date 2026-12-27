import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';
import '../../games/art/game_flag.dart';
import '../motion/challenge_motion.dart';

/// A team's lane: it runs to its place when it appears, with its flag.
class FriendRaceLane extends StatelessWidget {
  final String label;
  final String value;

  /// Of the best score.
  final double share;
  final Color color;
  final Color track;
  final Duration delay;
  final bool wide;

  const FriendRaceLane({super.key, required this.label, required this.value, required this.share, required this.color, required this.track, required this.delay, required this.wide});

  static const _run = Duration(milliseconds: 1100);

  @override
  Widget build(BuildContext context) {
    final height = wide ? 40.0 : 30.0;
    final style = GamePalette.text(wide ? 16 : 14, weight: FontWeight.w700, color: Colors.white);
    final total = delay + _run;
    // It waits its turn inside the same animation.
    final curve = Interval(delay.inMilliseconds / total.inMilliseconds, 1, curve: const Cubic(.3, .9, .3, 1));

    return MergeSemantics(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: style)),
          const SizedBox(width: 8),
          Text(value, style: style),
        ]),
        SizedBox(height: wide ? 4 : 2),
        Container(
          height: height,
          decoration: BoxDecoration(color: track, borderRadius: BorderRadius.circular(99)),
          child: TweenAnimationBuilder<double>(
            // The best leaves room for its flag at the end.
            tween: Tween(begin: 0, end: share.clamp(0.0, 1.0) * .92),
            duration: ChallengeMotion.of(context, total),
            curve: curve,
            builder: (context, v, flag) => LayoutBuilder(builder: (context, box) {
              final reach = height + (box.maxWidth - height) * v;
              return Stack(clipBehavior: Clip.none, children: [
                Container(width: reach, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(99))),
                Positioned(left: reach - height * .55, bottom: 1, child: flag!),
              ]);
            }),
            child: GameFlag(color: Colors.white, size: wide ? 29 : 23),
          ),
        ),
      ]),
    );
  }
}
