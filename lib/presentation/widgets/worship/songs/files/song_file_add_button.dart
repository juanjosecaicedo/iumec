import 'package:material_ui/material_ui.dart';
import '../../../../../core/l10n/app_strings.dart';
import '../../../../../core/utils/worship_file_picker.dart';
import '../../../../providers/worship_song_files_provider.dart';
import 'song_file_name_dialog.dart';

/// "+": upload files from the device or add a link.
class SongFileAddButton extends StatelessWidget {
  final WorshipSongFilesProvider provider;

  const SongFileAddButton({super.key, required this.provider});

  Future<void> _upload(BuildContext context) async {
    final picked = await pickWorshipFiles(songFileExtensions);
    if (picked.skipped.isNotEmpty && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${context.tr('Tipo de archivo no admitido')}: '
            '${picked.skipped.join(', ')}',
          ),
        ),
      );
    }
    if (picked.files.isNotEmpty) await provider.upload(picked.files);
  }

  Future<void> _link(BuildContext context) async {
    final v = await showSongFileNameDialog(context, newLink: true);
    if (v != null) await provider.addLink(v.name, v.url!);
  }

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: context.tr('Añadir archivo'),
      enabled: !provider.busy,
      icon: const Icon(Icons.add),
      onSelected: (v) => v == 'file' ? _upload(context) : _link(context),
      itemBuilder: (_) => [
        PopupMenuItem(
          value: 'file',
          child: ListTile(
            leading: const Icon(Icons.upload_file),
            title: Text(context.tr('Subir archivo')),
            subtitle: Text(context.tr('Audio, PDF, documentos o imágenes')),
          ),
        ),
        PopupMenuItem(
          value: 'link',
          child: ListTile(
            leading: const Icon(Icons.link),
            title: Text(context.tr('Añadir enlace')),
          ),
        ),
      ],
    );
  }
}
