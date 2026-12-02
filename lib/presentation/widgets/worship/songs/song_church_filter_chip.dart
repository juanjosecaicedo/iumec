import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/worship_songs_provider.dart';
import 'song_filter_chip.dart';
import 'song_filter_option_sheet.dart';

/// "Iglesia" chip of the shared library: narrows to one sharing church.
class SongChurchFilterChip extends StatelessWidget {
  final WorshipSongsProvider provider;

  const SongChurchFilterChip({super.key, required this.provider});

  void _apply(String? id) {
    final f = provider.filters;
    final match = provider.facets.churches.where((c) => '${c.id}' == id);
    provider.setFilters(
      f.withChurch(
        id == null ? null : int.tryParse(id),
        match.isEmpty ? null : match.first.name,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final f = provider.filters;
    final churches = provider.facets.churches;
    final title = context.tr('Iglesia');
    return SongFilterChip(
      label: f.churchId == null ? title : '$title: ${f.churchName ?? ''}',
      active: f.churchId != null,
      enabled: churches.isNotEmpty || f.churchId != null,
      onTap: () => showSongFilterOptionSheet(
        context,
        title: title,
        options: {for (final c in churches) '${c.id}': c.name},
        selected: f.churchId?.toString(),
        onSelected: _apply,
      ),
    );
  }
}
