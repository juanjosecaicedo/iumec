import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'confetti_painter.dart';

/// Confetti that rains over its parent for [duration], then stops. Change
/// [playKey] to throw it again. Shows nothing when the device asks for
/// reduced motion. Never takes taps.
class ConfettiBurst extends StatefulWidget {
  final List<Color> colors;
  final int count;
  final Duration duration;
  final int playKey;

  const ConfettiBurst({
    super.key,
    required this.colors,
    this.count = 36,
    this.duration = const Duration(seconds: 6),
    this.playKey = 0,
  });

  @override
  State<ConfettiBurst> createState() => _ConfettiBurstState();
}

class _ConfettiBurstState extends State<ConfettiBurst> with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 3200));
  late final List<ConfettiPiece> _pieces = ConfettiPiece.generate(widget.count, widget.colors.length);
  Timer? _stop;
  bool _running = false;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _play();
    }
  }

  @override
  void didUpdateWidget(ConfettiBurst old) {
    super.didUpdateWidget(old);
    if (old.playKey != widget.playKey) _play();
  }

  void _play() {
    if (MediaQuery.of(context).disableAnimations) return;
    _stop?.cancel();
    setState(() => _running = true);
    _controller.repeat();
    _stop = Timer(widget.duration, () {
      _controller.stop();
      if (mounted) setState(() => _running = false);
    });
  }

  @override
  void dispose() {
    _stop?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_running) return const SizedBox.shrink();
    return IgnorePointer(
      child: ExcludeSemantics(
        child: CustomPaint(
          size: Size.infinite,
          painter: ConfettiPainter(progress: _controller, pieces: _pieces, colors: widget.colors),
        ),
      ),
    );
  }
}

/// Confetti in the app's own palette, for the dark celebration surfaces:
/// white, grays and the active green.
List<Color> birthdayConfettiColors(ColorScheme cs) => [
      cs.onInverseSurface,
      cs.primary,
      cs.outline,
      cs.primaryContainer,
      cs.inversePrimary,
    ];
