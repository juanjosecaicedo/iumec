import 'package:material_ui/material_ui.dart';

/// Font size 10-36; saved when the thumb is released.
class ChartFontSlider extends StatefulWidget {
  final int value;
  final ValueChanged<int> onChanged;

  const ChartFontSlider({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  State<ChartFontSlider> createState() => _ChartFontSliderState();
}

class _ChartFontSliderState extends State<ChartFontSlider> {
  late double _value = widget.value.clamp(10, 36).toDouble();

  @override
  void didUpdateWidget(ChartFontSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      _value = widget.value.clamp(10, 36).toDouble();
    }
  }

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      children: [
        Text('A', style: TextStyle(fontSize: 12, color: muted)),
        Expanded(
          child: Slider(
            min: 10,
            max: 36,
            divisions: 26,
            value: _value,
            label: '${_value.round()}',
            onChanged: (v) => setState(() => _value = v),
            onChangeEnd: (v) => widget.onChanged(v.round()),
          ),
        ),
        Text('A', style: TextStyle(fontSize: 20, color: muted)),
      ],
    );
  }
}
