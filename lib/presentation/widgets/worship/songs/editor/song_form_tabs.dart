import 'package:material_ui/material_ui.dart';
import '../../../../providers/worship_songs_provider.dart';
import '../song_form_actions.dart';
import '../song_form_controller.dart';
import '../song_form_fields.dart';
import 'song_content_tab.dart';
import 'song_folder_picker.dart';
import 'song_structure_tab.dart';

/// The three tabs of the song editor: Details, Content and Structure (or the
/// spinner / error while an existing song loads).
class SongFormTabs extends StatelessWidget {
  final SongFormController form;
  final WorshipSongsProvider provider;
  final ({bool loading, bool failed, bool saving}) state;
  final String? error;
  final VoidCallback onRetry;
  final VoidCallback onSave;
  final VoidCallback onChanged;

  const SongFormTabs({
    super.key,
    required this.form,
    required this.provider,
    required this.state,
    required this.onRetry,
    required this.onSave,
    required this.onChanged,
    this.error,
  });

  @override
  Widget build(BuildContext context) {
    if (state.loading) return const Center(child: CircularProgressIndicator());
    if (state.failed) return SongFormLoadError(error: error, onRetry: onRetry);
    return TabBarView(
      children: [
        ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SongFormFields(form: form, onChanged: onChanged),
            SongFolderPicker(
              provider: provider,
              form: form,
              onChanged: onChanged,
            ),
            SongFormActions(
              error: error,
              saving: state.saving,
              onSave: onSave,
            ),
          ],
        ),
        SongContentTab(form: form, onChanged: onChanged),
        SongStructureTab(form: form, onChanged: onChanged),
      ],
    );
  }
}
