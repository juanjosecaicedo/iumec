import 'package:material_ui/material_ui.dart';
import '../../../../../core/l10n/app_strings.dart';
import '../../../../providers/worship_song_files_provider.dart';
import 'song_file_tile.dart';

const _groups = {
  'audio': 'Audio',
  'document': 'Documentos',
  'image': 'Imágenes',
  'link': 'Enlaces',
};

/// The files grouped by kind; an error, or a hint when there are none.
class SongFilesList extends StatelessWidget {
  final WorshipSongFilesProvider provider;

  const SongFilesList({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        if (provider.error != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              context.tr(provider.error!),
              style: TextStyle(color: cs.error),
            ),
          ),
        for (final g in _groups.entries)
          if (provider.ofKind(g.key).isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.only(top: 16, bottom: 4),
              child: Text(
                context.tr(g.value).toUpperCase(),
                style: TextStyle(
                  fontSize: 12,
                  letterSpacing: 0.7,
                  fontWeight: FontWeight.w600,
                  color: cs.onSurfaceVariant,
                ),
              ),
            ),
            for (final f in provider.ofKind(g.key))
              SongFileTile(file: f, provider: provider),
          ],
        if (provider.files.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 48),
            child: Column(
              children: [
                Icon(Icons.upload_file, size: 40, color: cs.onSurfaceVariant),
                const SizedBox(height: 12),
                Text(
                  context.tr(
                    'Sube audio, PDF, documentos o imágenes, o añade un enlace con +.',
                  ),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
