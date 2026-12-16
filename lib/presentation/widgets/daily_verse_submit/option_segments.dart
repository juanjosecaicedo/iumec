import 'package:material_ui/material_ui.dart';

/// One option of a [OptionSegments]: a value with a text or an icon.
class SegmentOption<T> {
  final T value;
  final String label;
  final IconData? icon;
  final TextStyle? style;

  const SegmentOption(this.value, this.label, {this.icon, this.style});
}

/// Equal-width choices on a gray track; the chosen one is green.
class OptionSegments<T> extends StatelessWidget {
  final List<SegmentOption<T>> options;
  final T selected;
  final ValueChanged<T> onChanged;

  const OptionSegments({super.key, required this.options, required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: cs.surfaceContainer, borderRadius: BorderRadius.circular(14)),
      child: Row(children: [
        for (final (i, o) in options.indexed) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(child: _segment(context, o, cs)),
        ],
      ]),
    );
  }

  Widget _segment(BuildContext context, SegmentOption<T> o, ColorScheme cs) {
    final active = o.value == selected;
    final color = active ? cs.primary : cs.onSurface;
    return Semantics(
      button: true,
      selected: active,
      label: o.label,
      excludeSemantics: o.icon != null,
      child: Material(
        color: active ? cs.primaryContainer : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => onChanged(o.value),
          child: SizedBox(
            height: 44,
            child: Center(
              child: o.icon != null
                  ? Tooltip(message: o.label, child: Icon(o.icon, size: 20, color: color))
                  : Text(o.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: (o.style ?? const TextStyle()).copyWith(
                        fontSize: 14, color: color, fontWeight: active ? FontWeight.w600 : FontWeight.w400)),
            ),
          ),
        ),
      ),
    );
  }
}
