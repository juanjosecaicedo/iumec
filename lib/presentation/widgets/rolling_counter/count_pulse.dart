import 'package:material_ui/material_ui.dart';
import 'rolling_motion.dart';

/// Makes [child] (the icon of a total) beat once each time [value] grows.
class CountPulse extends StatefulWidget {
  final int value;
  final Widget child;

  const CountPulse({super.key, required this.value, required this.child});

  @override
  State<CountPulse> createState() => _CountPulseState();
}

class _CountPulseState extends State<CountPulse> with SingleTickerProviderStateMixin {
  late final _beat = AnimationController(vsync: this, duration: RollingMotion.pulse);
  late final _scale = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.18).chain(CurveTween(curve: Curves.easeOut)), weight: 1),
    TweenSequenceItem(tween: Tween(begin: 1.18, end: 1.0).chain(CurveTween(curve: Curves.easeOut)), weight: 1),
  ]).animate(_beat);

  @override
  void didUpdateWidget(CountPulse old) {
    super.didUpdateWidget(old);
    if (widget.value > old.value && !MediaQuery.disableAnimationsOf(context)) _beat.forward(from: 0);
  }

  @override
  void dispose() {
    _beat.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(scale: _scale, child: widget.child);
}
