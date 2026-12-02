import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import 'song_filter_sheet_header.dart';

/// Tempo range picker; [onApplied] gets (min, max), or (null, null) to clear.
Future<void> showSongTempoSheet(
  BuildContext context, {
  required int min,
  required int max,
  required int? currentMin,
  required int? currentMax,
  required void Function(int? min, int? max) onApplied,
}) {
  if (max <= min) max = min + 1;
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheet) => _TempoSheet(
      min: min,
      max: max,
      initial: RangeValues(
        (currentMin ?? min).clamp(min, max).toDouble(),
        (currentMax ?? max).clamp(min, max).toDouble(),
      ),
      active: currentMin != null || currentMax != null,
      onApplied: onApplied,
    ),
  );
}

class _TempoSheet extends StatefulWidget {
  final int min;
  final int max;
  final RangeValues initial;
  final bool active;
  final void Function(int? min, int? max) onApplied;

  const _TempoSheet({
    required this.min,
    required this.max,
    required this.initial,
    required this.active,
    required this.onApplied,
  });

  @override
  State<_TempoSheet> createState() => _TempoSheetState();
}

class _TempoSheetState extends State<_TempoSheet> {
  late RangeValues _values = widget.initial;

  void _done(int? lo, int? hi) {
    Navigator.of(context).pop();
    widget.onApplied(lo, hi);
  }

  @override
  Widget build(BuildContext context) {
    final lo = _values.start.round();
    final hi = _values.end.round();
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SongFilterSheetHeader(
              title: context.tr('Tempo'),
              onClear: widget.active ? () => _done(null, null) : null,
            ),
            Text('$lo–$hi bpm'),
            RangeSlider(
              min: widget.min.toDouble(),
              max: widget.max.toDouble(),
              divisions: widget.max - widget.min,
              values: _values,
              labels: RangeLabels('$lo', '$hi'),
              onChanged: (v) => setState(() => _values = v),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => _done(
                  lo == widget.min && hi == widget.max ? null : lo,
                  lo == widget.min && hi == widget.max ? null : hi,
                ),
                child: Text(context.tr('Aplicar')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
