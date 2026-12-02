import 'chordpro_parser.dart';

/// One section of a song as the editor shows it: a name ("Coro"), the lyrics
/// with chords in brackets, and the team's note for it.
class SongSectionText {
  final String name;
  final String body;
  final String note;

  const SongSectionText({this.name = '', this.body = '', this.note = ''});
}

/// Splits ChordPro into the editor's sections and joins them back. A section is
/// a block between blank lines whose first line is a label: "[Coro]" (not a
/// chord) or "{c: Coro}". The API reads sections the same way.
class SongSections {
  static final _label = RegExp(r'^\s*\[([^\[\]]+)\]\s*$');
  static final _directive = RegExp(
    r'^\s*\{(?:c|comment|ci|soc|sov|sob|'
    r'start_of_chorus|start_of_verse|start_of_bridge)\s*:\s*(.+)\}\s*$',
    caseSensitive: false,
  );

  static String? label(String line) {
    final bracket = _label.firstMatch(line);
    if (bracket != null && !ChordProParser.isChord(bracket.group(1)!)) {
      return bracket.group(1)!.trim();
    }
    return _directive.firstMatch(line)?.group(1)?.trim();
  }

  static List<SongSectionText> parse(
    String content, [
    Map<String, String> notes = const {},
  ]) {
    final blocks = content
        .replaceAll('\r\n', '\n')
        .split(RegExp(r'\n\s*\n'))
        .map((b) => b.replaceAll(RegExp(r'^\n+|\n+$'), ''))
        .where((b) => b.trim().isNotEmpty);
    return [
      for (final block in blocks) _section(block.split('\n'), notes),
    ];
  }

  static SongSectionText _section(
    List<String> lines,
    Map<String, String> notes,
  ) {
    final name = label(lines.first);
    if (name == null) return SongSectionText(body: lines.join('\n'));
    return SongSectionText(
      name: name,
      body: lines.skip(1).join('\n'),
      note: noteFor(notes, name) ?? '',
    );
  }

  /// Blank lines inside a section would split it in two, so they are dropped.
  static String serialize(List<SongSectionText> sections) => sections
      .map((s) {
        final body = s.body.replaceAll(RegExp(r'\n\s*\n'), '\n').trim();
        final name = s.name.trim();
        return name.isEmpty ? body : '[$name]\n$body'.trim();
      })
      .where((b) => b.isNotEmpty)
      .join('\n\n');

  static Map<String, String> notes(List<SongSectionText> sections) => {
    for (final s in sections)
      if (s.name.trim().isNotEmpty && s.note.trim().isNotEmpty)
        s.name.trim(): s.note.trim(),
  };

  static String? noteFor(Map<String, String> notes, String name) {
    for (final e in notes.entries) {
      if (e.key.trim().toLowerCase() == name.trim().toLowerCase()) {
        return e.value;
      }
    }
    return null;
  }

  /// Positions of the sections whose name (ignoring case and spaces) is used
  /// more than once. The API rejects a song with repeated section names.
  static List<int> duplicateIndexes(List<String> names) {
    final keys = [for (final n in names) n.trim().toLowerCase()];
    return [
      for (var i = 0; i < keys.length; i++)
        if (keys[i].isNotEmpty &&
            keys.indexOf(keys[i]) != keys.lastIndexOf(keys[i]))
          i,
    ];
  }
}
