import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/worship_songs_provider.dart';
import 'song_filter_option_sheet.dart';

/// "Canciones ▾" over the folder being shown; tapping it picks a folder.
class SongLibraryTitle extends StatelessWidget {
  final WorshipSongsProvider provider;

  const SongLibraryTitle({super.key, required this.provider});

  void _pickFolder(BuildContext context) {
    final folders = provider.folders;
    showSongFilterOptionSheet(
      context,
      title: context.tr('Carpetas'),
      options: {
        for (final f in folders) '${f.id}': '${f.name} · ${f.songsCount}',
      },
      selected: provider.filters.folderId?.toString(),
      onSelected: (id) => provider.setFolder(
        id == null ? null : folders.firstWhere((f) => '${f.id}' == id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final canPick = !provider.shared && provider.folders.isNotEmpty;
    final folder = provider.shared ? null : provider.filters.folderName;
    return Semantics(
      button: canPick,
      label: context.tr('Cambiar carpeta'),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: canPick ? () => _pickFolder(context) : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(context.tr('Canciones')),
                  if (canPick) const Icon(Icons.expand_more, size: 20),
                ],
              ),
              if (canPick)
                Text(
                  folder ?? context.tr('Todas las canciones'),
                  style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
