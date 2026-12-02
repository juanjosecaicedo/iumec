/// Pure parser of the ChordPro text the chart endpoint returns: chords in
/// square brackets over the syllable they belong to, `[Verso 1]` or `{Coro}`
/// lines as section headers.
sealed class ChartItem {
  const ChartItem();
}

class ChartSection extends ChartItem {
  final String title;
  const ChartSection(this.title);
}

class ChartBlank extends ChartItem {
  const ChartBlank();
}

/// A chord (empty when none) and the lyric text that follows it.
class ChartSegment {
  final String chord;
  final String text;
  const ChartSegment(this.chord, this.text);

  @override
  bool operator ==(Object other) =>
      other is ChartSegment && other.chord == chord && other.text == text;

  @override
  int get hashCode => Object.hash(chord, text);
}

class ChartLine extends ChartItem {
  final List<ChartSegment> segments;
  const ChartLine(this.segments);

  bool get hasChords => segments.any((s) => s.chord.isNotEmpty);
  String get plainText => segments.map((s) => s.text).join();

  /// Chords with no lyrics, e.g. "([E] [G#m] [B2])": read on a single row.
  bool get chordsOnly => hasChords && !_words.hasMatch(plainText);

  static final _words = RegExp(r'[\p{L}\p{N}]', unicode: true);
}

class ChordProParser {
  static final _bracket = RegExp(r'\[([^\[\]\r\n]*)\]');
  static final _directive = RegExp(r'^\s*\{(.*)\}\s*$');
  static final _onlyBracket = RegExp(r'^\s*\[([^\[\]]+)\]\s*$');
  // American (A-G), numbers (1-7) or numerals (I-VII) with qualities, extensions & bass.
  static final _chord = RegExp(
    r'^(?:[A-G][#b♯♭]?|[#b♯♭]?(?:[1-7]|[IiVv]+))'
    r'(?:\((?:maj|min|dim|aug|sus|add|no|m|M|\+|-|\d|#|b|♯|♭|,)+\)|'
    r'maj|min|dim|aug|sus|add|no|m|M|°|ø|o|\+|-|\d|#|b|♯|♭)*'
    r'(?:/(?:[A-G][#b♯♭]?|[#b♯♭]?(?:[1-7]|[IiVv]+)))?$',
  );
  static final _skipDirective = RegExp(
    r'^(soc|eoc|sov|eov|sob|eob|start_of_|end_of_|define|capo|key|tempo)',
  );

  static bool isChord(String token) => _chord.hasMatch(token.trim());

  static List<ChartItem> parse(String content) {
    final items = <ChartItem>[];
    for (final raw in content.split(RegExp(r'\r\n|\n|\r'))) {
      final item = _parseLine(raw);
      if (item == null) continue;
      if (item is ChartBlank && (items.isEmpty || items.last is ChartBlank)) {
        continue;
      }
      items.add(item);
    }
    while (items.isNotEmpty && items.last is ChartBlank) {
      items.removeLast();
    }
    return items;
  }

  static ChartItem? _parseLine(String raw) {
    if (raw.trim().isEmpty) return const ChartBlank();
    final directive = _directive.firstMatch(raw);
    if (directive != null) {
      final body = directive.group(1)!.trim();
      if (_skipDirective.hasMatch(body.toLowerCase())) return null;
      final label = body.contains(':')
          ? body.split(':').skip(1).join(':')
          : body;
      return label.trim().isEmpty ? null : ChartSection(label.trim());
    }
    final only = _onlyBracket.firstMatch(raw);
    if (only != null && !isChord(only.group(1)!)) {
      return ChartSection(only.group(1)!.trim());
    }
    return ChartLine(_segments(raw));
  }

  static List<ChartSegment> _segments(String line) {
    final result = <ChartSegment>[];
    var last = 0;
    String chord = '';
    for (final m in _bracket.allMatches(line)) {
      final text = line.substring(last, m.start);
      if (text.isNotEmpty || chord.isNotEmpty) {
        result.add(ChartSegment(chord, text));
      }
      chord = m.group(1)!.trim();
      last = m.end;
    }
    final tail = line.substring(last);
    if (tail.isNotEmpty || chord.isNotEmpty) {
      result.add(ChartSegment(chord, tail));
    }
    return result;
  }
}
