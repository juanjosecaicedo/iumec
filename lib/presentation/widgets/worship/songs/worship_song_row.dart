import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_song.dart';
import '../common/worship_badge.dart';
import '../common/worship_key_chip.dart';
import 'song_copy_button.dart';
import 'song_favorite_button.dart';
import 'song_row_title.dart';

/// One song of the library: title, artist or church, the lyric line a search
/// matched, key, files and the saved heart; in the shared library, copy.
class WorshipSongRow extends StatelessWidget {
  final WorshipSong song;
  final bool shared;
  final bool inLibrary;
  final bool copying;

  /// Open beside the list on wide screens.
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onCopy;
  final VoidCallback? onEdit;
  final VoidCallback? onFavorite;

  const WorshipSongRow({
    super.key,
    required this.song,
    required this.shared,
    required this.onTap,
    this.inLibrary = false,
    this.copying = false,
    this.selected = false,
    this.onCopy,
    this.onEdit,
    this.onFavorite,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? cs.surfaceContainerHigh : null,
          border: Border(bottom: BorderSide(color: cs.outlineVariant)),
        ),
        child: Row(
          children: [
            Expanded(child: SongRowTitle(song: song, shared: shared)),
            const SizedBox(width: 10),
            WorshipKeyChip(song.defaultKey),
            if (!shared && song.hasFiles)
              Tooltip(
                message: context.tr('Tiene archivos'),
                child: Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: Icon(
                    Icons.attach_file,
                    size: 18,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ),
            if (shared) ...[
              const SizedBox(width: 12),
              if (inLibrary)
                WorshipBadge(
                  context.tr('En tu biblioteca'),
                  tone: WorshipTone.positive,
                  icon: Icons.check,
                )
              else if (onCopy != null)
                SongCopyButton(onPressed: copying ? null : onCopy),
            ] else
              SongFavoriteButton(
                favorite: song.isFavorite,
                onPressed: onFavorite,
              ),
            if (onEdit != null)
              IconButton(
                tooltip: context.tr('Editar canción'),
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined),
              ),
          ],
        ),
      ),
    );
  }
}
