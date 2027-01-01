import 'dart:math';
import 'package:material_ui/material_ui.dart';
import 'rolling_digits.dart';
import 'rolling_motion.dart';

/// A total whose digits roll to the new number when it changes: up when it
/// grows, down when it drops. Changes that arrive while it rolls are joined
/// and it goes straight to the latest. Still at first and with reduced motion.
class RollingCounter extends StatefulWidget {
  final int value;
  final TextStyle? style;

  /// Shows nothing at zero; the number opens its place with the first one.
  final bool hideZero;

  /// Space before the number, gone with it.
  final double gap;

  const RollingCounter({super.key, required this.value, this.style, this.hideZero = false, this.gap = 0});

  @override
  State<RollingCounter> createState() => _RollingCounterState();
}

class _RollingCounterState extends State<RollingCounter> with SingleTickerProviderStateMixin {
  late final _roll = AnimationController(vsync: this)..addStatusListener(_onStatus);
  late int _from = widget.value, _to = widget.value;
  List<RollingColumn> _columns = const [];

  String _text(int value) => widget.hideZero && value <= 0 ? '' : '$value';

  @override
  void didUpdateWidget(RollingCounter old) {
    super.didUpdateWidget(old);
    if (!_roll.isAnimating) _next();
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && mounted) setState(_next);
  }

  void _next() {
    if (_to == widget.value) return;
    _from = _to;
    _to = widget.value;
    if (MediaQuery.disableAnimationsOf(context)) return;
    _columns = RollingColumn.between(_text(_from), _text(_to), up: _to > _from);
    final end = _columns.fold(0, (longest, column) => max(longest, column.end));
    _roll
      ..duration = Duration(milliseconds: end)
      ..forward(from: 0);
  }

  @override
  void dispose() {
    _roll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = DefaultTextStyle.of(context).style
        .merge(widget.style)
        .copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    if (!_roll.isAnimating) {
      final text = _text(_to);
      if (text.isEmpty) return const SizedBox.shrink();
      return Padding(padding: EdgeInsets.only(left: widget.gap), child: Text(text, style: style));
    }
    return Semantics(
      label: '$_to',
      excludeSemantics: true,
      child: AnimatedBuilder(
        animation: _roll,
        builder: (context, _) {
          final elapsed = _roll.value * _roll.duration!.inMilliseconds;
          final open = RollingMotion.curve.transform(min(1, elapsed / RollingMotion.width));
          final gap = _text(_from).isEmpty ? open : (_text(_to).isEmpty ? 1 - open : 1.0);
          return Padding(
            padding: EdgeInsets.only(left: widget.gap * gap),
            child: RollingDigits(columns: _columns, up: _to > _from, elapsed: elapsed, style: style),
          );
        },
      ),
    );
  }
}
