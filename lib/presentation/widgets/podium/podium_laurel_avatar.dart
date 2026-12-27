import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../member_avatar/member_avatar_view.dart';
import 'podium_laurel_painter.dart';

/// Avatar of one of the first three places: its medal ring inside a laurel
/// with stars. Shared by the daily challenge and the word search podiums.
class PodiumLaurelAvatar extends StatefulWidget {
  final int rank;
  final String name;
  final String initials;
  final String? url;

  /// Diameter of the medal ring; the laurel takes the space around it.
  final double size;

  /// On a painted stage, where the medal keeps its light tones in dark mode.
  final bool onScene;

  const PodiumLaurelAvatar({super.key, required this.rank, required this.name, required this.initials, this.url, required this.size, this.onScene = false});

  @override
  State<PodiumLaurelAvatar> createState() => _PodiumLaurelAvatarState();
}

class _PodiumLaurelAvatarState extends State<PodiumLaurelAvatar>
    with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  late final AnimationController _entrance = AnimationController(vsync: this, duration: PodiumLaurelPainter.duration);
  bool _started = false;

  /// So the laurel does not grow again when the podium scrolls back in.
  @override
  bool get wantKeepAlive => true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _entrance.value = 1;
    } else if (!_started) {
      _entrance.forward();
    }
    _started = true;
  }

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final tone = LuminaFaithDesignSystem.medalTone(context, widget.rank, onScene: widget.onScene)!;
    // The ring has radius 30 on the laurel's 100 grid. On very narrow columns
    // the whole drawing shrinks instead of overflowing.
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: RepaintBoundary(
        child: CustomPaint(
          painter: PodiumLaurelPainter(rank: widget.rank, color: tone.ring, leafColor: tone.leaf, progress: _entrance),
          child: SizedBox.square(
            dimension: widget.size / .6,
            child: Center(
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: tone.ring, width: 2)),
                child: MemberAvatarView(
                  name: widget.name,
                  initials: widget.initials,
                  url: widget.url,
                  size: widget.size - 8,
                  background: tone.soft,
                  foreground: tone.ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
