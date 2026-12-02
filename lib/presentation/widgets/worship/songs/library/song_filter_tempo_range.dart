import 'package:material_ui/material_ui.dart';
import '../../../../../core/l10n/app_strings.dart';
import '../../../../../domain/entities/worship_song_filters.dart';

/// Tempo range of the advanced filter; the full range means no tempo filter.
class SongFilterTempoRange extends StatelessWidget {
  final int min;
  final int max;
  final WorshipSongFilters filters;
  final void Function(int? min, int? max) onChanged;

  const SongFilterTempoRange({
    super.key,
    required this.min,
    required this.max,
    required this.filters,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final values = RangeValues(
      (filters.tempoMin ?? min).clamp(min, max).toDouble(),
      (filters.tempoMax ?? max).clamp(min, max).toDouble(),
    );
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  context.tr('Tempo'),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              Text(
                '${values.start.round()} – ${values.end.round()} bpm',
                style: TextStyle(color: cs.onSurfaceVariant),
              ),
            ],
          ),
          RangeSlider(
            min: min.toDouble(),
            max: max.toDouble(),
            values: values,
            onChanged: (v) {
              final lo = v.start.round();
              final hi = v.end.round();
              onChanged(lo <= min ? null : lo, hi >= max ? null : hi);
            },
          ),
        ],
      ),
    );
  }
}
