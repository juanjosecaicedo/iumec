import 'package:material_ui/material_ui.dart';
import '../../../../../core/l10n/app_strings.dart';
import '../../../../../core/utils/diatonic_chords.dart';

/// The chords of the song's key over the keyboard; scroll for the variants.
class SongChordBar extends StatelessWidget {
  final String songKey;
  final ValueChanged<String> onInsert;

  const SongChordBar({
    super.key,
    required this.songKey,
    required this.onInsert,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final chords = DiatonicChords.of(songKey);
    if (chords.main.isEmpty) return const SizedBox.shrink();
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
        decoration: BoxDecoration(
          color: cs.surfaceContainerLow,
          border: Border(top: BorderSide(color: cs.outlineVariant)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${context.tr('Acordes en')} $songKey',
              style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final c in chords.main) _chip(c, outlined: false),
                  for (final c in chords.variants) _chip(c, outlined: true),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String chord, {required bool outlined}) => Padding(
    padding: const EdgeInsets.only(right: 6),
    child: outlined
        ? OutlinedButton(
            onPressed: () => onInsert(chord),
            child: Text(chord),
          )
        : FilledButton.tonal(
            onPressed: () => onInsert(chord),
            child: Text(
              chord,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
  );
}
