import 'package:material_ui/material_ui.dart';
import 'rolling_motion.dart';

/// One frame of a rolling number, [elapsed] milliseconds after it started.
class RollingDigits extends StatelessWidget {
  final List<RollingColumn> columns;
  final bool up;
  final double elapsed;
  final TextStyle style;

  const RollingDigits({super.key, required this.columns, required this.up, required this.elapsed, required this.style});

  @override
  Widget build(BuildContext context) {
    final digit = TextPainter(
      text: TextSpan(text: '0', style: style),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final size = digit.size;
    digit.dispose();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [for (final column in columns) _column(column, size)],
    );
  }

  static double _ease(num elapsed, num duration) =>
      RollingMotion.curve.transform((elapsed / duration).clamp(0, 1).toDouble());

  Widget _column(RollingColumn column, Size size) {
    final steps = column.steps;
    final start = elapsed - RollingMotion.delay(column.place);
    final at = steps == 0 ? 0.0 : _ease(start, RollingMotion.roll(steps)) * steps;
    final width = switch (column.path) {
      ['', _] => _ease(elapsed, RollingMotion.width),
      [_, ''] => 1 - _ease(start - RollingMotion.roll(steps) / 2, RollingMotion.width),
      _ => 1.0,
    };
    final current = at.floor().clamp(0, steps);
    final offset = (at - current) * (up ? -1 : 1);
    return ClipRect(
      child: SizedBox(
        width: size.width * width,
        height: size.height,
        child: Stack(
          children: [
            _number(column.path[current], offset, size),
            if (current < steps) _number(column.path[current + 1], offset + (up ? 1 : -1), size),
          ],
        ),
      ),
    );
  }

  Widget _number(String text, double line, Size size) => Positioned(
    left: 0,
    top: line * size.height,
    width: size.width,
    height: size.height,
    child: Text(text, textAlign: TextAlign.center, softWrap: false, style: style),
  );
}
