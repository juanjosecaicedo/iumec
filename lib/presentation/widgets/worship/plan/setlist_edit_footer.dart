import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/worship_setlist_editor_provider.dart';
import 'add_moment_sheet.dart';
import 'add_song_sheet.dart';

/// "Agregar canción" and "Agregar momento" under the list.
class SetlistEditFooter extends StatelessWidget {
  const SetlistEditFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final editor = context.read<WorshipSetlistEditorProvider>();
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        children: [
          OutlinedButton.icon(
            onPressed: () => showAddSongSheet(context, editor),
            icon: const Icon(Icons.music_note_outlined),
            label: Text(context.tr('Agregar canción')),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => showAddMomentSheet(context, editor),
            icon: const Icon(Icons.add),
            label: Text(context.tr('Agregar momento')),
          ),
        ],
      ),
    );
  }
}
