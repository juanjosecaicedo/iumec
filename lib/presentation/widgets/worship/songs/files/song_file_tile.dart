import 'package:material_ui/material_ui.dart';
import '../../../../../core/l10n/app_strings.dart';
import '../../../../../core/utils/url_launcher_util.dart';
import '../../../../../domain/entities/worship_song_file.dart';
import '../../../../providers/worship_song_files_provider.dart';
import 'song_file_name_dialog.dart';

IconData _icon(String kind) => switch (kind) {
  'audio' => Icons.headphones_outlined,
  'image' => Icons.image_outlined,
  'link' => Icons.link,
  _ => Icons.description_outlined,
};

/// One file: opens outside the app; the menu renames or deletes it.
class SongFileTile extends StatelessWidget {
  final WorshipSongFile file;
  final WorshipSongFilesProvider provider;

  const SongFileTile({super.key, required this.file, required this.provider});

  Future<void> _rename(BuildContext context) async {
    final v = await showSongFileNameDialog(
      context,
      name: file.name,
      url: file.kind == 'link' ? file.url : null,
    );
    if (v != null) await provider.rename(file, v.name, url: v.url);
  }

  Future<void> _delete(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text('${context.tr('Eliminar')} «${file.name}»'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: Text(context.tr('Cancelar')),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(true),
            child: Text(context.tr('Eliminar')),
          ),
        ],
      ),
    );
    if (ok == true) await provider.delete(file);
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(_icon(file.kind)),
      title: Text(file.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      onTap: file.url == null ? null : () => openExternalUrl(file.url),
      trailing: PopupMenuButton<String>(
        tooltip: context.tr('Opciones del archivo'),
        enabled: !provider.busy,
        onSelected: (v) => v == 'rename' ? _rename(context) : _delete(context),
        itemBuilder: (_) => [
          PopupMenuItem(value: 'rename', child: Text(context.tr('Renombrar'))),
          PopupMenuItem(value: 'delete', child: Text(context.tr('Eliminar'))),
        ],
      ),
    );
  }
}
