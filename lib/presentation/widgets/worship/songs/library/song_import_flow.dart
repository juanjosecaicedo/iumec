import 'package:material_ui/material_ui.dart';
import '../../../../../core/errors/failures.dart';
import '../../../../../core/l10n/app_strings.dart';
import '../../../../../core/utils/worship_file_picker.dart';
import '../../../../providers/worship_songs_provider.dart';
import 'song_import_result_dialog.dart';

/// Picks ChordPro, text or PDF files and imports them into the folder being
/// shown, then tells what was imported and what could not be read.
Future<void> importSongFiles(
  BuildContext context,
  WorshipSongsProvider provider,
) async {
  final picked = await pickWorshipFiles(songImportExtensions);
  if (!context.mounted) return;
  if (picked.files.isEmpty) {
    if (picked.skipped.isNotEmpty) {
      showSongImportResultDialog(context, skipped: picked.skipped);
    }
    return;
  }
  final messenger = ScaffoldMessenger.of(context);
  messenger.showSnackBar(
    SnackBar(content: Text(context.tr('Importando canciones…'))),
  );
  try {
    final result = await provider.importSongs(picked.files.take(40).toList());
    if (!context.mounted) return;
    messenger.hideCurrentSnackBar();
    showSongImportResultDialog(context, result: result, skipped: picked.skipped);
  } on Failure catch (f) {
    if (!context.mounted) return;
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(context.tr(f.message))));
  }
}
