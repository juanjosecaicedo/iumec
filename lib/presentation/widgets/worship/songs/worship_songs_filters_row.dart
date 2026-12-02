import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/worship_songs_provider.dart';
import 'song_church_filter_chip.dart';
import 'song_filter_chip.dart';
import 'song_filter_option_sheet.dart';
import 'song_tempo_filter_chip.dart';

/// Horizontally scrollable chips: key, theme, artist, church (shared only)
/// and tempo.
/// Each opens a bottom sheet with the values the library actually has.
class WorshipSongsFiltersRow extends StatelessWidget {
  final WorshipSongsProvider provider;

  const WorshipSongsFiltersRow({super.key, required this.provider});

  void _pick(
    BuildContext context,
    String title,
    List<String> values,
    String? selected,
    ValueChanged<String?> apply,
  ) {
    showSongFilterOptionSheet(
      context,
      title: title,
      options: {for (final v in values) v: v},
      selected: selected,
      onSelected: apply,
    );
  }

  @override
  Widget build(BuildContext context) {
    final f = provider.filters;
    final facets = provider.facets;
    final key = context.tr('Tono');
    final theme = context.tr('Tema');
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: 8,
        children: [
          // The mockup shows "all keys" selected until one key is picked.
          SongFilterChip(
            label: f.key == null
                ? context.tr('Todos los tonos')
                : '$key: ${f.key}',
            active: true,
            onTap: () => _pick(
              context,
              key,
              facets.keys,
              f.key,
              (v) => provider.setFilters(f.withKey(v)),
            ),
          ),
          SongFilterChip(
            label: f.theme == null ? theme : '$theme: ${f.theme}',
            active: f.theme != null,
            enabled: facets.themes.isNotEmpty || f.theme != null,
            onTap: () => _pick(
              context,
              theme,
              facets.themes,
              f.theme,
              (v) => provider.setFilters(f.withTheme(v)),
            ),
          ),
          SongFilterChip(
            label: f.artist == null
                ? context.tr('Artista')
                : '${context.tr('Artista')}: ${f.artist}',
            active: f.artist != null,
            enabled: facets.artists.isNotEmpty || f.artist != null,
            onTap: () => _pick(
              context,
              context.tr('Artista'),
              facets.artists,
              f.artist,
              (v) => provider.setFilters(f.withArtist(v)),
            ),
          ),
          if (provider.shared) SongChurchFilterChip(provider: provider),
          SongTempoFilterChip(provider: provider),
        ],
      ),
    );
  }
}
