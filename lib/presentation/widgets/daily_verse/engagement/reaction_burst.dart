import 'package:material_ui/material_ui.dart';
import 'reaction_emoji.dart';
import 'reaction_tray_motion.dart';

/// Six copies of the picked reaction that float up and fade out.
/// Purely decorative: ignores pointers and is hidden from screen readers.
class ReactionBurst extends StatefulWidget {
  final String type;

  const ReactionBurst({super.key, required this.type});

  @override
  State<ReactionBurst> createState() => _ReactionBurstState();
}

/// Start x, horizontal drift, delay (fraction), rise and final rotation.
typedef _Spot = (double, double, double, double, double);

class _ReactionBurstState extends State<ReactionBurst>
    with SingleTickerProviderStateMixin {
  static const double _width = 240, _height = 340;
  static const List<_Spot> _spots = [
    (-24.0, -40.0, 0.00, 260.0, -0.30),
    (0.0, 10.0, 0.04, 320.0, 0.00),
    (24.0, 48.0, 0.08, 240.0, 0.28),
    (-12.0, 0.0, 0.14, 300.0, 0.10),
    (12.0, -30.0, 0.19, 280.0, -0.20),
    (30.0, 20.0, 0.24, 250.0, 0.25),
  ];

  late final _c = AnimationController(vsync: this, duration: ReactionTrayMotion.burst)..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _particle(_Spot s) {
    final (x, drift, delay, rise, turn) = s;
    final t = ((_c.value - delay) / 0.75).clamp(0.0, 1.0);
    if (t == 0) return const SizedBox.shrink();
    final e = Curves.easeOutCubic.transform(t);
    final opacity = t < 0.15 ? t / 0.15 : 1 - (t - 0.15) / 0.85;
    return Positioned(
      left: _width / 2 + x + drift * e - 16,
      bottom: rise * e,
      child: Opacity(
        opacity: opacity.clamp(0.0, 1.0),
        child: Transform.rotate(
          angle: turn * e,
          child: Transform.scale(
            scale: 0.5 + 0.9 * e,
            child: ReactionEmoji(type: widget.type, size: 30),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ExcludeSemantics(
        child: SizedBox(
          width: _width,
          height: _height,
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) => Stack(
              clipBehavior: Clip.none,
              children: [for (final s in _spots) _particle(s)],
            ),
          ),
        ),
      ),
    );
  }
}
