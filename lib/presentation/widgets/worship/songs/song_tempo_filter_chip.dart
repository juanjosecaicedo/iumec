import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/worship_songs_provider.dart';
import 'song_filter_chip.dart';
import 'song_filter_tempo_sheet.dart';

/// "Tempo" chip: disabled when every song has the same (or no) tempo.
class SongTempoFilterChip extends StatelessWidget {
  final WorshipSongsProvider provider;

  const SongTempoFilterChip({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final f = provider.filters;
    final facets = provider.facets;
    return SongFilterChip(
      label: f.hasTempo
          ? '${f.tempoMin ?? facets.tempoMin}–'
                '${f.tempoMax ?? facets.tempoMax} bpm'
          : context.tr('Tempo'),
      active: f.hasTempo,
      enabled: facets.hasTempoRange || f.hasTempo,
      onTap: () => showSongTempoSheet(
        context,
        min: facets.tempoMin ?? f.tempoMin ?? 1,
        max: facets.tempoMax ?? f.tempoMax ?? 500,
        currentMin: f.tempoMin,
        currentMax: f.tempoMax,
        onApplied: (lo, hi) => provider.setFilters(f.withTempo(lo, hi)),
      ),
    );
  }
}
