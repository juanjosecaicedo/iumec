import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'challenge_motion.dart';

/// Fades and lifts its child into place when it first appears. Give each item
/// of a list its [index] so they arrive one after another.
class ChallengeFadeIn extends StatefulWidget {
  final Widget child;
  final int index;
  /// How far below its place it starts, as a share of its own height.
  final double offset;

  const ChallengeFadeIn({
    super.key,
    required this.child,
    this.index = 0,
    this.offset = 0.08,
  });

  @override
  State<ChallengeFadeIn> createState() => _ChallengeFadeInState();
}

class _ChallengeFadeInState extends State<ChallengeFadeIn> {
  bool _visible = false;
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_visible || _timer != null) return;
    if (ChallengeMotion.reduced(context)) {
      _visible = true;
      return;
    }
    // Cap the delay so long lists never keep people waiting.
    final steps = widget.index.clamp(0, 8);
    _timer = Timer(ChallengeMotion.stagger * steps, () {
      if (mounted) setState(() => _visible = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final duration = ChallengeMotion.of(context, ChallengeMotion.normal);
    return AnimatedOpacity(
      opacity: _visible ? 1 : 0,
      duration: duration,
      curve: ChallengeMotion.enter,
      child: AnimatedSlide(
        offset: _visible ? Offset.zero : Offset(0, widget.offset),
        duration: duration,
        curve: ChallengeMotion.enter,
        child: widget.child,
      ),
    );
  }
}

/// Wraps each widget so the list arrives item by item.
List<Widget> staggered(List<Widget> children) => [
      for (final (index, child) in children.indexed)
        ChallengeFadeIn(index: index, child: child),
    ];
