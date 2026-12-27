import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../daily_challenge/motion/challenge_motion.dart';
import 'rank_backdrop_painter.dart';
import 'rank_skin.dart';

/// Behind the podium: beams that sway and sparkles for the daily challenge;
/// clouds that drift over the hills for the word search.
class RankBackdrop extends StatefulWidget {
  final RankSkin skin;
  final WordSkyColors colors;

  const RankBackdrop({super.key, required this.skin, required this.colors});

  @override
  State<RankBackdrop> createState() => _RankBackdropState();
}

class _RankBackdropState extends State<RankBackdrop> with SingleTickerProviderStateMixin {
  // Every move in it fits a whole number of times.
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 260));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ChallengeMotion.reduced(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: RepaintBoundary(
          child: CustomPaint(painter: widget.skin.isWords ? RankHillsPainter(_c, widget.colors) : RankBeamsPainter(_c)),
        ),
      );
}
