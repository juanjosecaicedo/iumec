import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/utils/url_launcher_util.dart';
import '../../../../domain/entities/worship_song_file.dart';

IconData _icon(String kind) => switch (kind) {
  'audio' => Icons.headphones_outlined,
  'image' => Icons.image_outlined,
  'link' => Icons.link,
  _ => Icons.description_outlined,
};

/// Audio, documents, images and links of the song; each opens outside the app.
Future<void> showChartFilesSheet(
  BuildContext context,
  List<WorshipSongFile> files,
) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (_) => SafeArea(
      child: files.isEmpty
          ? Padding(
              padding: const EdgeInsets.all(24),
              child: Text(context.tr('Esta canción no tiene archivos.')),
            )
          : ListView(
              shrinkWrap: true,
              children: [
                for (final f in files)
                  ListTile(
                    leading: Icon(_icon(f.kind)),
                    title: Text(
                      f.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: const Icon(Icons.open_in_new, size: 18),
                    onTap: () => openExternalUrl(f.url),
                  ),
              ],
            ),
    ),
  );
}
