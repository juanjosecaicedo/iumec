import 'package:material_ui/material_ui.dart';
import '../../../../../core/l10n/app_strings.dart';
import '../../../../providers/worship_songs_provider.dart';
import 'song_folder_actions.dart';
import 'song_import_flow.dart';

/// The "+" of the Songs tab: new song, import files or create a folder.
class SongAddMenu extends StatelessWidget {
  final WorshipSongsProvider provider;
  final VoidCallback onNewSong;

  const SongAddMenu({
    super.key,
    required this.provider,
    required this.onNewSong,
  });

  void _open(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheet) {
      void run(VoidCallback action) {
        Navigator.of(sheet).pop();
        action();
      }

      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _option(
              context,
              Icons.edit_outlined,
              'Nueva canción',
              'Escribe letra y acordes, y arma la estructura',
              () => run(onNewSong),
            ),
            _option(
              context,
              Icons.upload_file_outlined,
              'Importar archivos',
              'ChordPro, texto o PDF; hasta 40 archivos',
              () => run(() => importSongFiles(context, provider)),
            ),
            _option(
              context,
              Icons.create_new_folder_outlined,
              'Crear carpeta',
              'Agrupa canciones: Navidad, Santa Cena…',
              () => run(() => createSongFolder(context, provider)),
            ),
            const SizedBox(height: 8),
          ],
        ),
      );
    },
  );

  Widget _option(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) => ListTile(
    leading: Icon(icon),
    title: Text(context.tr(title)),
    subtitle: Text(context.tr(subtitle)),
    onTap: onTap,
  );

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: context.tr('Añadir a la biblioteca'),
      icon: const Icon(Icons.add),
      onPressed: () => _open(context),
    );
  }
}
