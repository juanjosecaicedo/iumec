import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'ws_fx.dart';

/// Draws over [child] the words flying from the grid to their chips.
class WsFlightLayer extends StatelessWidget {
  final WsFx fx;
  final Widget child;

  const WsFlightLayer({super.key, required this.fx, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(key: fx.layerKey, fit: StackFit.expand, children: [
      child,
      ListenableBuilder(
        listenable: fx,
        builder: (context, _) => IgnorePointer(
          child: ExcludeSemantics(
            child: Stack(children: [for (final f in fx.flights) _FlyingWord(key: ValueKey(f.word), flight: f)]),
          ),
        ),
      ),
    ]);
  }
}

class _FlyingWord extends StatelessWidget {
  final WsFlight flight;

  const _FlyingWord({super.key, required this.flight});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 600),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(color: flight.color, borderRadius: BorderRadius.circular(999)),
        child: Text(
          flight.label,
          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: 2),
        ),
      ),
      builder: (context, t, child) {
        final at = Offset.lerp(flight.from, flight.to, Curves.easeInOutCubic.transform(t))!;
        // It rises and grows a little before it goes.
        final lift = math.sin(t * math.pi);
        return Positioned(
          left: at.dx,
          top: at.dy - 18 * lift,
          child: FractionalTranslation(
            translation: const Offset(-0.5, -0.5),
            child: Transform.scale(scale: 1.25 - 0.45 * t + 0.15 * lift, child: child),
          ),
        );
      },
    );
  }
}
