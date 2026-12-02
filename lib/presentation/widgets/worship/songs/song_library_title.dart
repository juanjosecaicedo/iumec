import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/worship_songs_provider.dart';
import 'library/song_folders_sheet.dart';

/// "Canciones ▾" over the folder being shown; tapping it opens the folders.
class SongLibraryTitle extends StatelessWidget {
  final WorshipSongsProvider provider;
  final bool canManage;

  const SongLibraryTitle({
    super.key,
    required this.provider,
    this.canManage = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final canPick =
        !provider.shared && (provider.folders.isNotEmpty || canManage);
    final folder = provider.shared ? null : provider.filters.folderName;
    return Semantics(
      button: canPick,
      label: context.tr('Cambiar carpeta'),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: canPick
            ? () => showSongFoldersSheet(
                context,
                provider,
                canManage: canManage,
              )
            : null,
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
