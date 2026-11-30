import 'package:material_ui/material_ui.dart';
import 'challenge_motion.dart';

/// Gently grows and shrinks its child a few times to draw the eye (the streak
/// flame), then rests. Never loops forever.
class ChallengePulse extends StatefulWidget {
  final Widget child;
  final bool active;
  final int times;

  const ChallengePulse({
    super.key,
    required this.child,
    this.active = true,
    this.times = 3,
  });

  @override
  State<ChallengePulse> createState() => _ChallengePulseState();
}

class _ChallengePulseState extends State<ChallengePulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );
  late final Animation<double> _scale = Tween(begin: 1.0, end: 1.18)
      .chain(CurveTween(curve: Curves.easeInOut))
      .animate(_controller);

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started || !widget.active || ChallengeMotion.reduced(context)) return;
    _started = true;
    _run();
  }

  Future<void> _run() async {
    try {
      for (var i = 0; i < widget.times && mounted; i++) {
        await _controller.forward().orCancel;
        await _controller.reverse().orCancel;
      }
    } on TickerCanceled {
      // The widget went away mid-pulse.
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      ScaleTransition(scale: _scale, child: widget.child);
}
