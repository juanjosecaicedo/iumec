import 'package:material_ui/material_ui.dart';
import '../daily_challenge/motion/challenge_motion.dart';
import 'rank_rows.dart';

/// Scrolls the list so the member's [row] is in the middle, when it opens and
/// each time [focusId] changes.
class RankScroll extends StatefulWidget {
  final Object focusId;
  final int row;
  final Widget child;

  const RankScroll({super.key, required this.focusId, required this.row, required this.child});

  @override
  State<RankScroll> createState() => _RankScrollState();
}

class _RankScrollState extends State<RankScroll> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _focus(jump: true));
  }

  @override
  void didUpdateWidget(RankScroll old) {
    super.didUpdateWidget(old);
    if (old.focusId == widget.focusId && old.row == widget.row) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => _focus());
  }

  void _focus({bool jump = false}) {
    if (!mounted || !_scroll.hasClients || widget.row < 0) return;
    final place = _scroll.position;
    final middle = (widget.row + .5) * RankRows.rowHeight - place.viewportDimension / 2;
    final target = middle.clamp(0.0, place.maxScrollExtent);
    if (jump || ChallengeMotion.reduced(context)) return _scroll.jumpTo(target);
    _scroll.animateTo(target, duration: ChallengeMotion.normal, curve: ChallengeMotion.enter);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(controller: _scroll, child: widget.child);
}
