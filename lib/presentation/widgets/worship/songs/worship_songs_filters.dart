import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/worship_songs_provider.dart';
import 'worship_segmented.dart';
import 'worship_song_search_field.dart';
import 'worship_songs_filters_row.dart';

/// Own / shared switch, search box and filter chips above the list.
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
            selected: provider.shared ? 'shared' : 'own',
            options: {
              'own': context.tr('Mi biblioteca'),
              'shared': context.tr('Compartidas'),
            },
            onChanged: (v) => provider.setShared(v == 'shared'),
          ),
          WorshipSongSearchField(onChanged: provider.setSearch),
          Align(
            alignment: Alignment.centerLeft,
            child: WorshipSongsFiltersRow(provider: provider),
          ),
        ],
      ),
    );
  }
}
