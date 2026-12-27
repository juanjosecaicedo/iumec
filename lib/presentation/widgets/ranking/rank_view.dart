import 'package:material_ui/material_ui.dart';
import 'rank_layout.dart';
import 'rank_models.dart';
import 'rank_show.dart';
import 'rank_skin.dart';

/// A ranking on screen, for both games. [stageId] changes with the period (or
/// who is compared) and plays everything again; [moveId] changes when the
/// member's move arrives and plays only that part.
class RankView extends StatefulWidget {
  final RankSkin skin;
  final Object stageId;
  final Object moveId;
  final RankMove? move;
  final List<RankEntry> podium;
  final List<RankEntry> rows;
  final RankParts parts;

  const RankView({super.key, required this.skin, required this.stageId, required this.moveId, required this.move, required this.podium, required this.rows, required this.parts});

  @override
  State<RankView> createState() => _RankViewState();
}

class _RankViewState extends State<RankView> with SingleTickerProviderStateMixin {
  late final RankShow _show = RankShow(this);
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _show.play(context, widget.move, loud: false);
  }

  @override
  void didUpdateWidget(RankView old) {
    super.didUpdateWidget(old);
    if (old.stageId != widget.stageId) {
      _show.play(context, widget.move, loud: true);
    } else if (old.moveId != widget.moveId) {
      // The podium is already up: go on from the member's row.
      _show.play(context, widget.move, from: _show.clock.value.clamp(0, 1200).toDouble(), loud: false);
    }
  }

  @override
  void dispose() {
    _show.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      RankLayout(skin: widget.skin, stageId: widget.stageId, show: _show, podium: widget.podium, rows: widget.rows, parts: widget.parts);
}
