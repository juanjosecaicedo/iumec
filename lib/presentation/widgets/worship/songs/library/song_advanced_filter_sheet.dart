import 'package:material_ui/material_ui.dart';
import '../../../../../core/l10n/app_strings.dart';
import '../../../../../domain/entities/worship_song_filters.dart';
import '../../../../providers/worship_songs_provider.dart';
import '../song_filter_sheet_header.dart';
import 'song_filter_pills.dart';
import 'song_filter_tempo_range.dart';

/// "Filtro avanzado": artist, theme, key, tempo and (shared library) church in
/// one sheet. Nothing changes until "Ver canciones".
Future<void> showSongAdvancedFilterSheet(
  BuildContext context,
  WorshipSongsProvider provider,
) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => _AdvancedFilterSheet(provider: provider),
);

class _AdvancedFilterSheet extends StatefulWidget {
  final WorshipSongsProvider provider;
  const _AdvancedFilterSheet({required this.provider});

  @override
  State<_AdvancedFilterSheet> createState() => _AdvancedFilterSheetState();
}

class _AdvancedFilterSheetState extends State<_AdvancedFilterSheet> {
  late WorshipSongFilters _f = widget.provider.filters;

  void _set(WorshipSongFilters f) => setState(() => _f = f);

  @override
  Widget build(BuildContext context) {
    final p = widget.provider;
    final facets = p.facets;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          children: [
            SongFilterSheetHeader(
              title: context.tr('Filtro avanzado'),
              onClear: _f.isActive ? () => _set(_f.cleared()) : null,
            ),
            SongFilterPills(
              title: context.tr('Artista'),
              options: facets.artists,
              selected: _f.artist,
              onSelected: (v) => _set(_f.withArtist(v)),
            ),
            SongFilterPills(
              title: context.tr('Tema'),
              options: facets.themes,
              selected: _f.theme,
              onSelected: (v) => _set(_f.withTheme(v)),
            ),
            SongFilterPills(
              title: context.tr('Tono'),
              options: facets.keys,
              selected: _f.key,
              onSelected: (v) => _set(_f.withKey(v)),
            ),
            if (p.shared)
              SongFilterPills(
                title: context.tr('Iglesia'),
                options: [for (final c in facets.churches) c.name],
                selected: _f.churchName,
                onSelected: (v) {
                  final c = facets.churches.where((c) => c.name == v);
                  _set(_f.withChurch(c.firstOrNull?.id, c.firstOrNull?.name));
                },
              ),
            if (facets.hasTempoRange)
              SongFilterTempoRange(
                min: facets.tempoMin!,
                max: facets.tempoMax!,
                filters: _f,
                onChanged: (min, max) => _set(_f.withTempo(min, max)),
              ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () {
                Navigator.of(context).pop();
                p.setFilters(_f);
              },
              child: Text(context.tr('Ver canciones')),
            ),
          ],
        ),
      ),
    );
  }
}
