import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/worship_songs_provider.dart';
import 'library/song_filter_button.dart';
import 'worship_segmented.dart';
import 'worship_song_search_field.dart';
import 'worship_songs_filters_row.dart';

/// Library / saved / shared switch, search box and filter chips above the list.
class WorshipSongsFilters extends StatelessWidget {
  final WorshipSongsProvider provider;

  const WorshipSongsFilters({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        spacing: 12,
        children: [
          WorshipSegmented(
            height: 36,
            selected: provider.library.name,
            options: {
              SongLibrary.own.name: context.tr('Biblioteca'),
              SongLibrary.saved.name: context.tr('Guardadas'),
              SongLibrary.shared.name: context.tr('Otras iglesias'),
            },
            onChanged: (v) => provider.setLibrary(SongLibrary.values.byName(v)),
          ),
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: WorshipSongSearchField(onChanged: provider.setSearch),
              ),
              SongFilterButton(provider: provider),
            ],
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: WorshipSongsFiltersRow(provider: provider),
          ),
        ],
      ),
    );
  }
}
