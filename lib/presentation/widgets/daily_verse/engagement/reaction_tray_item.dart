import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/utils/daily_verse_formatters.dart';
import 'reaction_label_bubble.dart';
import 'reaction_tray_item_body.dart';
import 'reaction_tray_motion.dart';

/// One reaction of the story tray: bounces in after [index] × 60 ms, grows
/// with its label on hover/press/focus and pops when it becomes selected.
class ReactionTrayItem extends StatefulWidget {
  final String type;
  final int index;
  final bool selected;
  final bool dimmed;
  final VoidCallback onTap;
  final ValueChanged<bool> onActiveChanged;

  const ReactionTrayItem({super.key, required this.type, required this.index, required this.selected,
      required this.dimmed, required this.onTap, required this.onActiveChanged});

  @override
  State<ReactionTrayItem> createState() => _ReactionTrayItemState();
}

class _ReactionTrayItemState extends State<ReactionTrayItem>
    with TickerProviderStateMixin {
  late final _entry = AnimationController(vsync: this, duration: ReactionTrayMotion.entry);
  late final _pop = AnimationController(vsync: this, duration: ReactionTrayMotion.pop);
  Timer? _delay;
  bool _hover = false, _pressed = false, _focused = false;
  bool get _active => _hover || _pressed || _focused;
  bool get _reduce => MediaQuery.disableAnimationsOf(context);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_delay != null || _entry.value > 0) return;
    if (_reduce) {
      _entry.value = 1;
      return;
    }
    _delay = Timer(ReactionTrayMotion.stagger * widget.index, () {
      if (mounted) _entry.forward();
    });
  }

  @override
  void didUpdateWidget(ReactionTrayItem old) {
    super.didUpdateWidget(old);
    if (widget.selected && !old.selected && !_reduce) _pop.forward(from: 0);
  }

  void _set(VoidCallback change) {
    final was = _active;
    setState(change);
    if (was != _active) widget.onActiveChanged(_active);
  }

  @override
  void dispose() {
    _delay?.cancel();
    for (final c in [_entry, _pop]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final label = context.tr(dailyVerseReactionLabel[widget.type] ?? widget.type);
    return Semantics(
      button: true,
      selected: widget.selected,
      label: label,
      excludeSemantics: true,
      child: InkResponse(
        onTap: widget.onTap,
        onHover: (v) => _set(() => _hover = v),
        onHighlightChanged: (v) => _set(() => _pressed = v),
        onFocusChange: (v) => _set(() => _focused = v),
        customBorder: const CircleBorder(),
        highlightColor: Colors.transparent,
        splashColor: Colors.white.withValues(alpha: 0.12),
        child: ReactionTrayItemBody(
          type: widget.type,
          entry: _entry,
          pop: _pop,
          active: _active,
          dimmed: widget.dimmed,
          selected: widget.selected,
          label: ReactionLabelBubble(text: label, visible: _active),
        ),
      ),
    );
  }
}
