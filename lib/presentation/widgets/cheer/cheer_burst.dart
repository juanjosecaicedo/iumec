import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import 'cheer_particles.dart';

/// Plays a burst of confetti and [emoji] over the whole screen, from the center
/// of [child], every time [playKey] changes. It follows the child if the page
/// scrolls, never takes taps and stays still when the device asks for less motion.
class CheerBurst extends StatefulWidget {
  final String emoji;
  final int playKey;
  final Widget child;

  const CheerBurst({super.key, required this.emoji, required this.playKey, required this.child});

  @override
  State<CheerBurst> createState() => _CheerBurstState();
}

class _CheerBurstState extends State<CheerBurst> with SingleTickerProviderStateMixin {
  static const _area = Size(360, 620);
  static const _emojiSize = 32.0;
  static const _colors = LuminaFaithDesignSystem.celebrationTones;
  static final _pieces = cheerPieces(colors: _colors.length);

  final _link = LayerLink();
  final _portal = OverlayPortalController();
  late final _motion = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500))
    ..addStatusListener((status) {
      if (status.isCompleted) _portal.hide();
    });
  TextPainter? _emoji;

  @override
  void didUpdateWidget(CheerBurst old) {
    super.didUpdateWidget(old);
    if (old.playKey == widget.playKey || MediaQuery.disableAnimationsOf(context)) return;
    _emoji?.dispose();
    _emoji = TextPainter(
      text: TextSpan(text: widget.emoji, style: const TextStyle(fontSize: _emojiSize, height: 1)),
      textDirection: TextDirection.ltr,
    )..layout();
    // The overlay cannot change while this widget is being built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _portal.show();
      _motion.forward(from: 0);
    });
  }

  @override
  void dispose() {
    _motion.dispose();
    _emoji?.dispose();
    super.dispose();
  }

  Widget _burst(BuildContext context) => Positioned(
        width: _area.width,
        height: _area.height,
        child: CompositedTransformFollower(
          link: _link,
          showWhenUnlinked: false,
          targetAnchor: Alignment.center,
          followerAnchor: Alignment.center,
          child: IgnorePointer(
            child: CustomPaint(
              painter: CheerPainter(
                progress: _motion,
                pieces: _pieces,
                colors: _colors,
                emoji: _emoji!,
                emojiSize: _emojiSize,
              ),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => CompositedTransformTarget(
        link: _link,
        child: OverlayPortal(controller: _portal, overlayChildBuilder: _burst, child: widget.child),
      );
}
