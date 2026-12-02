import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_song_chart.dart';
import '../../../../domain/entities/worship_song_file.dart';

/// Title and artist, plus the clip with the number of attached files. With a
/// non-letter notation the subtitle says so ("Cifrado numérico · Tono G").
class ChartAppBar extends StatelessWidget implements PreferredSizeWidget {
  final WorshipSongChart? chart;
  final List<WorshipSongFile> files;
  final VoidCallback onFiles;

  const ChartAppBar({
    super.key,
    required this.chart,
    required this.files,
    required this.onFiles,
  });

  @override
  Size get preferredSize => const Size.fromHeight(60);

  String? _subtitle(BuildContext context) {
    final c = chart;
    if (c == null) return null;
    final notation = switch (c.notation) {
      'numbers' => 'Cifrado numérico',
      'numerals' => 'Cifrado romano',
      _ => null,
    };
    if (notation == null) return c.artist;
    return '${context.tr(notation)} · ${context.tr('Tono')} ${c.soundingKey}';
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final theme = Theme.of(context).textTheme;
    final subtitle = _subtitle(context);
    return AppBar(
      toolbarHeight: 60,
      shape: Border(bottom: BorderSide(color: cs.outlineVariant)),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            chart?.title ?? context.tr('Partitura'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.headlineSmall?.copyWith(
              fontSize: 17,
              height: 22 / 17,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (subtitle != null)
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
            ),
        ],
      ),
      actions: [
        IconButton(
          tooltip: context.tr('Archivos de la canción'),
          onPressed: onFiles,
          icon: Badge(
            isLabelVisible: files.isNotEmpty,
            label: Text('${files.length}'),
            child: const Icon(Icons.attach_file),
          ),
        ),
      ],
    );
  }
}
