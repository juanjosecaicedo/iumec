import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

bool _still(BuildContext context) => MediaQuery.of(context).disableAnimations;

/// Fades, rises and scales its child in after [delay]. With reduced motion
/// the child is simply there.
class Appear extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final double rise;
  final double fromScale;

  const Appear({super.key, required this.child, this.delay = Duration.zero, this.rise = 18, this.fromScale = 1});

  @override
  State<Appear> createState() => _AppearState();
}

class _AppearState extends State<Appear> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_still(context)) {
      _c.value = 1;
    } else if (_c.status == AnimationStatus.dismissed) {
      Future.delayed(widget.delay, () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curve = CurvedAnimation(parent: _c, curve: widget.fromScale < 1 ? Curves.easeOutBack : Curves.easeOutCubic);
    return AnimatedBuilder(
      animation: curve,
      child: widget.child,
      builder: (context, child) => Opacity(
        opacity: _c.value,
        child: Transform.translate(
          offset: Offset(0, (1 - curve.value) * widget.rise),
          child: Transform.scale(scale: widget.fromScale + (1 - widget.fromScale) * curve.value, child: child),
        ),
      ),
    );
  }
}

/// A looping animation value (0–1) for floating and pulsing decorations;
/// stays at [still] with reduced motion.
class Looping extends StatefulWidget {
  final Duration period;
  final double still;
  final Widget Function(BuildContext context, double t) builder;

  const Looping({super.key, required this.period, required this.builder, this.still = 0});

  @override
  State<Looping> createState() => _LoopingState();
}

class _LoopingState extends State<Looping> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: widget.period);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_still(context) && !_c.isAnimating) _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (context, _) => widget.builder(context, _still(context) ? widget.still : _c.value),
      );
}

/// Gently bobs its child up and down.
Widget floating(Widget child, {Duration period = const Duration(milliseconds: 3200), double phase = 0}) => Looping(
      period: period,
      builder: (context, t) => Transform.translate(
        offset: Offset(0, math.sin((t + phase) * math.pi * 2) * 6),
        child: child,
      ),
    );
