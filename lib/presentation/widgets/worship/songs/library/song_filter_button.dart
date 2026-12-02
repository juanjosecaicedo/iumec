import 'package:material_ui/material_ui.dart';
import '../../../../../core/l10n/app_strings.dart';
import '../../../../providers/worship_songs_provider.dart';
import 'song_advanced_filter_sheet.dart';

/// The tune icon beside the search box, with the number of active filters.
class SongFilterButton extends StatelessWidget {
  final WorshipSongsProvider provider;

  const SongFilterButton({super.key, required this.provider});

  int get _active {
    final f = provider.filters;
    return [
      f.key,
      f.theme,
      f.artist,
      f.churchId,
      f.hasTempo ? true : null,
    ].where((v) => v != null).length;
  }

  @override
  Widget build(BuildContext context) {
    final count = _active;
    return IconButton.filledTonal(
      tooltip: context.tr('Filtro avanzado'),
      isSelected: count > 0,
      onPressed: () => showSongAdvancedFilterSheet(context, provider),
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text('$count'),
        child: const Icon(Icons.tune),
      ),
    );
  }
}
