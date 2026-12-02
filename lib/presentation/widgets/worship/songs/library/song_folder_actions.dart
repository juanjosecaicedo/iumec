import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../../core/l10n/app_strings.dart';
import '../../../../../domain/entities/worship_song_folder.dart';
import '../../../../providers/worship_songs_provider.dart';
import 'song_folder_name_dialog.dart';

/// Asks for a name and creates a folder, telling the member if it failed.
Future<void> createSongFolder(
  BuildContext context,
  WorshipSongsProvider provider,
) async {
  final name = await showSongFolderNameDialog(context);
  if (name == null || !context.mounted) return;
  _report(context, await provider.saveFolder(name));
}

void _report(BuildContext context, String? error) {
  if (error == null || !context.mounted) return;
  ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(context.tr(error))));
}

/// Rename / delete menu of a folder row (song editors only).
class SongFolderActions extends StatelessWidget {
  final WorshipSongFolder folder;

  const SongFolderActions({super.key, required this.folder});

  Future<void> _rename(BuildContext context, WorshipSongsProvider p) async {
    final name = await showSongFolderNameDialog(context, initial: folder.name);
    if (name == null || name == folder.name || !context.mounted) return;
    _report(context, await p.saveFolder(name, id: folder.id));
  }

  Future<void> _delete(BuildContext context, WorshipSongsProvider p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text('${context.tr('Eliminar carpeta')} «${folder.name}»'),
        content: Text(context.tr('Sus canciones siguen en la biblioteca.')),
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
    if (ok == true && context.mounted) {
      _report(context, await p.deleteFolder(folder));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.read<WorshipSongsProvider>();
    return PopupMenuButton<String>(
      tooltip: context.tr('Opciones de la carpeta'),
      onSelected: (v) => v == 'rename' ? _rename(context, p) : _delete(context, p),
      itemBuilder: (_) => [
        PopupMenuItem(value: 'rename', child: Text(context.tr('Renombrar'))),
        PopupMenuItem(value: 'delete', child: Text(context.tr('Eliminar'))),
      ],
    );
  }
}
