/// The chords that fit a key, for the chord bar of the song editor: the seven
/// of the scale first, then common variants (sevenths, sus and slash chords).
class DiatonicChords {
  static const _sharps = 'C C# D D# E F F# G G# A A# B';
  static const _flats = 'C Db D Eb E F Gb G Ab A Bb B';
  static const _flatKeys = 'F Bb Eb Ab Db Gb Dm Gm Cm Fm Bbm Ebm';

  /// Semitones from the root and quality of each degree of the scale.
  static const _major = [
    (0, ''),
    (2, 'm'),
    (4, 'm'),
    (5, ''),
    (7, ''),
    (9, 'm'),
    (11, 'dim'),
  ];
  static const _minor = [
    (0, 'm'),
    (2, 'dim'),
    (3, ''),
    (5, 'm'),
    (7, 'm'),
    (8, ''),
    (10, ''),
  ];

  static ({List<String> main, List<String> variants}) of(String key) {
    final minor = key.endsWith('m');
    final rootName = minor ? key.substring(0, key.length - 1) : key;
    final sharps = _sharps.split(' ');
    final flats = _flats.split(' ');
    var root = sharps.indexOf(rootName);
    if (root < 0) root = flats.indexOf(rootName);
    if (root < 0) return (main: const <String>[], variants: const <String>[]);

    final scale = _flatKeys.split(' ').contains(key) ? flats : sharps;
    String note(int interval) => scale[(root + interval) % 12];
    final main = [
      for (final (interval, quality) in minor ? _minor : _major)
        '${note(interval)}$quality',
    ];
    final variants = minor
        ? [
            '${note(7)}7',
            '${main[0]}7',
            '${main[3]}7',
            '${note(10)}/${note(2)}',
          ]
        : [
            '${main[4]}7',
            '${main[0]}maj7',
            '${main[4]}sus4',
            '${main[3]}/${main[0]}',
            '${main[0]}/${note(4)}',
            '${note(2)}m7',
          ];
    return (main: main, variants: variants);
  }
}
