import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../../core/l10n/app_strings.dart';
import '../../../../providers/worship_songs_provider.dart';
import '../../agenda/agenda_chip.dart';
import '../song_form_controller.dart';

/// The folders the song is in; tap to add or take it out.
class SongFolderPicker extends StatefulWidget {
  final WorshipSongsProvider provider;
  final SongFormController form;
  final VoidCallback onChanged;

  const SongFolderPicker({
    super.key,
    required this.provider,
    required this.form,
    required this.onChanged,
  });

  @override
  State<SongFolderPicker> createState() => _SongFolderPickerState();
}

class _SongFolderPickerState extends State<SongFolderPicker> {
  @override
  void initState() {
    super.initState();
    widget.provider.loadFolders();
  }

  void _toggle(int id) {
    final ids = widget.form.folderIds;
    setState(() {
      if (!ids.remove(id)) ids.add(id);
    });
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: widget.provider,
      child: Consumer<WorshipSongsProvider>(
        builder: (_, p, _) {
          if (p.folders.isEmpty) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('Carpetas'),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final f in p.folders)
                      AgendaChip(
                        label: f.name,
                        selected: widget.form.folderIds.contains(f.id),
                        onTap: () => _toggle(f.id),
                      ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
