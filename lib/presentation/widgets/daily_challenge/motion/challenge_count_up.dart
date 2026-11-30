import 'package:material_ui/material_ui.dart';
import 'challenge_motion.dart';

/// A number that counts up to [value]; later changes count from the old value.
class ChallengeCountUp extends StatefulWidget {
  final int value;
  final TextStyle? style;
  final String prefix;
  final String suffix;

  const ChallengeCountUp({
    super.key,
    required this.value,
    this.style,
    this.prefix = '',
    this.suffix = '',
  });

  @override
  State<ChallengeCountUp> createState() => _ChallengeCountUpState();
}

class _ChallengeCountUpState extends State<ChallengeCountUp> {
  int _from = 0;

  @override
  void didUpdateWidget(ChallengeCountUp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) _from = oldWidget.value;
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      key: ValueKey(widget.value),
      tween: Tween(begin: _from.toDouble(), end: widget.value.toDouble()),
      duration: ChallengeMotion.of(context, ChallengeMotion.slow),
      curve: Curves.easeOutQuart,
      builder: (context, v, _) => Text(
        '${widget.prefix}${v.round()}${widget.suffix}',
        style: widget.style,
        semanticsLabel: '${widget.prefix}${widget.value}${widget.suffix}',
      ),
    );
  }
}
