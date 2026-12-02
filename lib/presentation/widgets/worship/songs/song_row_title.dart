import 'package:material_ui/material_ui.dart';
import '../../../../domain/entities/worship_song.dart';
import 'song_row_subtitle.dart';

/// Title, "{artist or church} · {tempo} bpm" and, after a search by lyrics, the
/// line that matched.
class SongRowTitle extends StatelessWidget {
  final WorshipSong song;
  final bool shared;

  const SongRowTitle({super.key, required this.song, required this.shared});

  String get _subtitle => [
    shared ? song.churchName : song.artist,
    if (song.tempo != null) '${song.tempo} bpm',
  ].where((e) => e != null && e.isNotEmpty).join(' · ');

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          song.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
        if (_subtitle.isNotEmpty)
          SongRowSubtitle(text: _subtitle, withDot: shared),
        if (song.lyricMatch != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              '…${song.lyricMatch}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                fontStyle: FontStyle.italic,
                color: cs.onSurface,
              ),
            ),
          ),
      ],
    );
  }
}
