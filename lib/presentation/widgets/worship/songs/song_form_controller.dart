import 'package:material_ui/material_ui.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/song_sections.dart';
import '../../../../domain/entities/worship_song.dart';
import 'editor/song_section_fields.dart';

/// Formats a song load/save error, surfacing 422 field errors when present.
String songFormError(Object error, String fallback) {
  if (error is ValidationFailure) {
    final details = error.fieldErrors.values.expand((e) => e).join(' ');
    return details.isNotEmpty ? details : error.message;
  }
  return error is Failure ? error.message : fallback;
}

/// The values of the song editor: details, one box per section and the order
/// the song is played in.
class SongFormController {
  final title = TextEditingController();
  final artist = TextEditingController();
  final tempo = TextEditingController();
  final meter = TextEditingController();
  final themes = TextEditingController();
  final description = TextEditingController();
  List<SongSectionFields> sections = [SongSectionFields()];
  List<WorshipSongPart> parts = [];
  List<int> folderIds = [];
  String key = 'G';
  bool minor = false;
  bool shared = false;

  String get songKey => minor ? '${key}m' : key;

  void fill(WorshipSong s) {
    title.text = s.title;
    artist.text = s.artist ?? '';
    tempo.text = s.tempo?.toString() ?? '';
    meter.text = s.timeSignature ?? '';
    themes.text = s.themes.join(', ');
    description.text = s.description ?? '';
    final parsed = SongSections.parse(s.content ?? '', s.sectionNotes);
    _disposeSections();
    sections = parsed.isEmpty
        ? [SongSectionFields()]
        : parsed.map(SongSectionFields.new).toList();
    parts = [...s.structure];
    folderIds = [...s.folderIds];
    minor = s.defaultKey.endsWith('m');
    key = s.defaultKey.replaceAll(RegExp(r'm$'), '');
    shared = s.isShared;
  }

  /// Names of the sections written in Content, for the Structure tab.
  List<String> get sectionNames => {
    for (final s in sections)
      if (s.name.text.trim().isNotEmpty) s.name.text.trim(),
  }.toList();

  String? _orNull(TextEditingController c) =>
      c.text.trim().isEmpty ? null : c.text.trim();

  WorshipSongDraft draft() {
    final texts = [for (final s in sections) s.value];
    final content = SongSections.serialize(texts);
    return WorshipSongDraft(
      title: title.text.trim(),
      artist: _orNull(artist),
      defaultKey: songKey,
      tempo: int.tryParse(tempo.text.trim()),
      timeSignature: _orNull(meter),
      themes: themes.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toSet()
          .take(4)
          .toList(),
      content: content.isEmpty ? null : content,
      shared: shared,
      description: _orNull(description),
      structure: parts,
      sectionNotes: SongSections.notes(texts),
      folderIds: folderIds,
    );
  }

  void _disposeSections() {
    for (final s in sections) {
      s.dispose();
    }
  }

  void dispose() {
    for (final c in [title, artist, tempo, meter, themes, description]) {
      c.dispose();
    }
    _disposeSections();
  }
}
