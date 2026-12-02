import 'package:material_ui/material_ui.dart';
import '../../../../core/errors/failures.dart';
import '../../../../domain/entities/worship_song.dart';

/// Formats a song load/save error, surfacing 422 field errors when present.
String songFormError(Object error, String fallback) {
  if (error is ValidationFailure) {
    final details = error.fieldErrors.values.expand((e) => e).join(' ');
    return details.isNotEmpty ? details : error.message;
  }
  return error is Failure ? error.message : fallback;
}

/// The values of the song form: text controllers plus key, mode and sharing.
class SongFormController {
  final title = TextEditingController();
  final artist = TextEditingController();
  final tempo = TextEditingController();
  final meter = TextEditingController();
  final themes = TextEditingController();
  final content = TextEditingController();
  String key = 'G';
  bool minor = false;
  bool shared = false;

  List<TextEditingController> get _all => [
    title,
    artist,
    tempo,
    meter,
    themes,
    content,
  ];

  void fill(WorshipSong s) {
    title.text = s.title;
    artist.text = s.artist ?? '';
    tempo.text = s.tempo?.toString() ?? '';
    meter.text = s.timeSignature ?? '';
    themes.text = s.themes.join(', ');
    content.text = s.content ?? '';
    minor = s.defaultKey.endsWith('m');
    key = s.defaultKey.replaceAll(RegExp(r'm$'), '');
    shared = s.isShared;
  }

  String? _orNull(TextEditingController c) =>
      c.text.trim().isEmpty ? null : c.text.trim();

  WorshipSongDraft draft() => WorshipSongDraft(
    title: title.text.trim(),
    artist: _orNull(artist),
    defaultKey: minor ? '${key}m' : key,
    tempo: int.tryParse(tempo.text.trim()),
    timeSignature: _orNull(meter),
    themes: themes.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toSet()
        .toList(),
    content: _orNull(content),
    shared: shared,
  );

  void dispose() {
    for (final c in _all) {
      c.dispose();
    }
  }
}
