import 'package:material_ui/material_ui.dart';
import '../../../../domain/entities/worship_song.dart';

/// "72 bpm", "4/4" and the first theme as small chips under the AppBar.
class ChartHeader extends StatelessWidget {
  final WorshipSong? song;

  const ChartHeader({super.key, this.song});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final labels = [
      if (song?.tempo != null) '${song!.tempo} bpm',
      if (song?.timeSignature?.isNotEmpty == true) song!.timeSignature!,
      if (song != null && song!.themes.isNotEmpty) song!.themes.first,
    ];
    if (labels.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final l in labels)
              Container(
                height: 32,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: cs.surfaceContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                // widthFactor 1: inside a Wrap a plain Center fills the row.
                child: Center(
                  widthFactor: 1,
                  child: Text(
                    l,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: cs.onSurface,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
