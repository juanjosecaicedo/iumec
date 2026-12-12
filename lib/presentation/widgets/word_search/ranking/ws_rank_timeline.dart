import 'package:material_ui/material_ui.dart';

/// Plays the ranking animation once each time [motionId] goes up and gives
/// its progress (0 to 1) to [builder]. With nothing to play, or with reduced
/// motion turned on, the progress is 1: the final state.
class WsRankTimeline extends StatefulWidget {
  final int motionId;
  final bool play;
  final Widget Function(BuildContext context, double t) builder;
  final VoidCallback? onDone;

  const WsRankTimeline({super.key, required this.motionId, required this.play, required this.builder, this.onDone});

  static const duration = Duration(milliseconds: 2200);

  /// Part of the timeline: rows slide, then the gain and the message appear.
  static double slide(double t) => const Interval(0.1, 0.55, curve: Curves.easeInOutCubic).transform(t);
  static double reveal(double t) => const Interval(0.55, 0.72, curve: Curves.easeOut).transform(t);

  @override
  State<WsRankTimeline> createState() => _WsRankTimelineState();
}

class _WsRankTimelineState extends State<WsRankTimeline> with SingleTickerProviderStateMixin {
  // Starts at the beginning when there is something to play, so the final state never flashes first.
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: WsRankTimeline.duration,
    value: widget.play && widget.motionId > 0 ? 0 : 1,
  );

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) widget.onDone?.call();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  @override
  void didUpdateWidget(WsRankTimeline old) {
    super.didUpdateWidget(old);
    if (old.motionId != widget.motionId) _start();
  }

  void _start() {
    if (!mounted || !widget.play || widget.motionId == 0) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
      return;
    }
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => widget.builder(context, widget.play ? _controller.value : 1),
    );
  }
}
