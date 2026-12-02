import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_song.dart';
import '../common/worship_badge.dart';
import '../common/worship_key_chip.dart';
import 'song_copy_button.dart';
import 'song_row_subtitle.dart';

/// One song of the library: title, artist or church, tempo, key and (in the
/// shared library) the copy action.
class WorshipSongRow extends StatelessWidget {
  final WorshipSong song;
  final bool shared;
  final bool inLibrary;
  final bool copying;
  final VoidCallback onTap;
  final VoidCallback? onCopy;
  final VoidCallback? onEdit;

  const WorshipSongRow({
    super.key,
    required this.song,
    required this.shared,
    required this.onTap,
    this.inLibrary = false,
    this.copying = false,
    this.onCopy,
    this.onEdit,
  });

  String get _subtitle => [
    shared ? song.churchName : song.artist,
    if (song.tempo != null) '${song.tempo} bpm',
  ].where((e) => e != null && e.isNotEmpty).join(' · ');

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: cs.outlineVariant)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    song.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                  if (_subtitle.isNotEmpty)
                    SongRowSubtitle(text: _subtitle, withDot: shared),
                ],
              ),
            ),
            const SizedBox(width: 12),
            WorshipKeyChip(song.defaultKey),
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
            ],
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
