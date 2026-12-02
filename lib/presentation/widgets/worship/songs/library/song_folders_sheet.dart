import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../../core/l10n/app_strings.dart';
import '../../../../providers/worship_songs_provider.dart';
import 'song_folder_actions.dart';
import 'song_folder_tile.dart';

/// "Ver canciones de": all songs or one folder. Song editors also create,
/// rename and delete folders here.
Future<void> showSongFoldersSheet(
  BuildContext context,
  WorshipSongsProvider provider, {
  required bool canManage,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => ChangeNotifierProvider.value(
    value: provider,
    child: Consumer<WorshipSongsProvider>(
      builder: (sheet, p, _) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
              child: Text(
                context.tr('Ver canciones de'),
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            SongFolderTile(
              name: context.tr('Todas las canciones'),
              icon: Icons.library_music_outlined,
              selected: p.filters.folderId == null,
              onTap: () => _pick(sheet, () => p.setFolder(null)),
            ),
            for (final f in p.folders)
              SongFolderTile(
                name: f.name,
                count: f.songsCount,
                selected: p.filters.folderId == f.id,
                onTap: () => _pick(sheet, () => p.setFolder(f)),
                actions: canManage ? SongFolderActions(folder: f) : null,
              ),
            if (canManage)
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 12, 8, 0),
                child: OutlinedButton.icon(
                  onPressed: () => createSongFolder(sheet, p),
                  icon: const Icon(Icons.create_new_folder_outlined),
                  label: Text(context.tr('Crear carpeta')),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 12, 8, 0),
              child: Text(
                context.tr(
                  'Una canción puede estar en varias carpetas. Borrar una carpeta no borra sus canciones.',
                ),
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  ),
);

void _pick(BuildContext sheet, VoidCallback select) {
  Navigator.of(sheet).pop();
  select();
}
