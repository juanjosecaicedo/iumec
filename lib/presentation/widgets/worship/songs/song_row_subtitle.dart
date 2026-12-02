import 'package:material_ui/material_ui.dart';

/// "{church} · {tempo} bpm" under a song title; the shared library puts a
/// neutral 8 px dot in front (never a color that comes from the API).
class SongRowSubtitle extends StatelessWidget {
  final String text;
  final bool withDot;

  const SongRowSubtitle({super.key, required this.text, this.withDot = false});

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Row(
        children: [
          if (withDot) ...[
            Container(
              key: const Key('songRowDot'),
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: muted, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
          ],
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: muted, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
