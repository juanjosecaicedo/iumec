import 'package:material_ui/material_ui.dart';
import '../../../../../core/utils/song_sections.dart';

/// The text controllers of one section box of the editor.
class SongSectionFields {
  final TextEditingController name;
  final TextEditingController note;
  final TextEditingController body;

  SongSectionFields([SongSectionText s = const SongSectionText()])
    : name = TextEditingController(text: s.name),
      note = TextEditingController(text: s.note),
      body = TextEditingController(text: s.body);

  SongSectionText get value =>
      SongSectionText(name: name.text, body: body.text, note: note.text);

  void dispose() {
    name.dispose();
    note.dispose();
    body.dispose();
  }
}
