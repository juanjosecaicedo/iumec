import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import 'chart_autoscroller.dart';

/// Speed of the autoscroll (pixels per second); saved when released.
class ChartSpeedBar extends StatefulWidget {
  final ChartAutoScroller scroller;
  final ValueChanged<int> onSaved;

  const ChartSpeedBar({
    super.key,
    required this.scroller,
    required this.onSaved,
  });

  @override
  State<ChartSpeedBar> createState() => _ChartSpeedBarState();
}

class _ChartSpeedBarState extends State<ChartSpeedBar> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Text(context.tr('Velocidad')),
          Expanded(
            child: Slider(
              min: 1,
              max: 100,
              value: widget.scroller.speed.clamp(1, 100).toDouble(),
              onChanged: (v) =>
                  setState(() => widget.scroller.speed = v.round()),
              onChangeEnd: (v) => widget.onSaved(v.round()),
            ),
          ),
        ],
      ),
    );
  }
}
