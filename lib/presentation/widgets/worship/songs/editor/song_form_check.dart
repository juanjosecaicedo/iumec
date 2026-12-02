import 'package:material_ui/material_ui.dart';
import '../../../../../core/l10n/app_strings.dart';
import '../../../../../core/utils/song_sections.dart';
import '../song_form_controller.dart';

const _duplicates =
    'Hay secciones con el mismo nombre. Cámbialas para poder guardar.';

/// Checks the song before saving. When something is wrong it opens the tab to
/// fix and returns the message to show; null when the song can be saved.
String? songFormProblem(BuildContext tabs, SongFormController form) {
  if (form.title.text.trim().isEmpty) {
    DefaultTabController.of(tabs).animateTo(0);
    return 'Escribe el título';
  }
  final names = [for (final s in form.sections) s.name.text];
  if (SongSections.duplicateIndexes(names).isNotEmpty) {
    DefaultTabController.of(tabs).animateTo(1);
    ScaffoldMessenger.of(tabs).showSnackBar(
      SnackBar(content: Text(tabs.tr(_duplicates))),
    );
    return _duplicates;
  }
  return null;
}
