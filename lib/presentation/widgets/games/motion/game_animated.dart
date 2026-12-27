import 'dart:async';
import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../daily_challenge/motion/challenge_motion.dart';
import 'game_move.dart';

/// Plays [move] on its child when it appears, after [delay], and again each
/// time [playId] changes; loops play while [play] is true. With reduced
/// motion the child is simply in its place.
class GameAnimated extends StatefulWidget {
  final GameMove move;
  final Widget child;
  final Duration delay;
  final Object? playId;
  final bool play;

  const GameAnimated(this.move, {super.key, required this.child, this.delay = Duration.zero, this.playId, this.play = true});

  @override
  State<GameAnimated> createState() => _GameAnimatedState();
}

class _GameAnimatedState extends State<GameAnimated> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: Duration(milliseconds: widget.move.ms));
  Timer? _wait;
  bool _started = false;

  /// Its place when nothing moves.
  double get _rest => widget.move.loop ? 0 : 1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) _start();
    _started = true;
  }

  @override
  void didUpdateWidget(GameAnimated old) {
    super.didUpdateWidget(old);
    if (old.move != widget.move) _c.duration = Duration(milliseconds: widget.move.ms);
    if (old.move != widget.move || old.playId != widget.playId || old.play != widget.play) _start();
  }

  void _start() {
    _wait?.cancel();
    if (!widget.play || ChallengeMotion.reduced(context)) {
      _c.stop();
      _c.value = _rest;
      return;
    }
    _c.value = 0;
    if (widget.delay == Duration.zero) return _run();
    _wait = Timer(widget.delay, _run);
  }

  void _run() {
    if (mounted) widget.move.loop ? _c.repeat() : _c.forward(from: 0);
  }

  @override
  void dispose() {
    _wait?.cancel();
    _c.dispose();
    super.dispose();
  }

  GameFrame _frame() {
    final frames = widget.move.frames;
    final next = frames.indexWhere((f) => f.at > _c.value);
    if (next < 0) return frames.last;
    final a = frames[next - 1], b = frames[next];
    return GameFrame.between(a, b, widget.move.curve.transform((_c.value - a.at) / (b.at - a.at)));
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        child: widget.child,
        builder: (context, child) {
          final f = _frame();
          final matrix = Matrix4.identity()
            ..setEntry(3, 2, f.flip == 0 ? 0 : 1 / 700)
            ..rotateZ(f.turn * math.pi / 180)
            ..rotateY(f.flip * math.pi / 180)
            ..multiply(Matrix4.diagonal3Values(f.scaleX, f.scaleY, 1));
          return Opacity(
            opacity: f.opacity.clamp(0.0, 1.0),
            child: FractionalTranslation(
              translation: Offset(0, f.drop),
              child: Transform.translate(
                offset: Offset(f.dx, f.dy),
                child: Transform(alignment: widget.move.origin, transform: matrix, child: child),
              ),
            ),
          );
        },
      );
}
