import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/core/utils/chart_sections.dart';
import 'package:iumec/core/utils/chordpro_parser.dart';

void main() {
  test('splits a line into chord + text segments', () {
    final items = ChordProParser.parse('[G]Sublime [G7]gracia [C]del [G]Señor');
    final line = items.single as ChartLine;
    expect(line.segments, const [
      ChartSegment('G', 'Sublime '),
      ChartSegment('G7', 'gracia '),
      ChartSegment('C', 'del '),
      ChartSegment('G', 'Señor'),
    ]);
    expect(line.hasChords, isTrue);
  });

  test('text before the first chord has no chord', () {
    final line =
        ChordProParser.parse('que a un [G]infeliz [D]salvó').single
            as ChartLine;
    expect(line.segments.first, const ChartSegment('', 'que a un '));
    expect(line.segments[1].chord, 'G');
  });

  test('bracket-only labels and directives are sections', () {
    final items = ChordProParser.parse(
      '[Verso 1]\n[G]Hola\n\n{Coro}\n{c: Puente}',
    );
    expect(items[0], isA<ChartSection>());
    expect((items[0] as ChartSection).title, 'Verso 1');
    expect(items[2], isA<ChartBlank>());
    expect((items[3] as ChartSection).title, 'Coro');
    expect((items[4] as ChartSection).title, 'Puente');
  });

  test('a line of only chords stays a chord line (chords view)', () {
    final line = ChordProParser.parse('[Am] [F] [C]').single as ChartLine;
    expect(line.segments.map((s) => s.chord), ['Am', 'F', 'C']);
    expect(line.plainText.trim(), isEmpty);
  });

  test('numbers and numerals are chords, section names are not', () {
    for (final c in ['1', '4/6', 'IV', 'ii', 'Bb', 'F#m7', 'G/B', 'Dsus4']) {
      expect(ChordProParser.isChord(c), isTrue, reason: c);
    }
    for (final s in ['Coro', 'Verso 1', 'Intro', 'Puente', 'Bridge']) {
      expect(ChordProParser.isChord(s), isFalse, reason: s);
    }
  });

  test('lyrics-only lines have no chords; blanks collapse and trim', () {
    final items = ChordProParser.parse('\n\nSolo letra\n\n\n\nOtra\n\n');
    expect(items.length, 3);
    expect((items.first as ChartLine).hasChords, isFalse);
    expect(items.last, isA<ChartLine>());
  });

  test('skips layout directives such as start_of_chorus', () {
    expect(
      ChordProParser.parse(
        '{start_of_chorus}\n[G]Hola\n{end_of_chorus}',
      ).length,
      1,
    );
  });

  test('a line of chords in parentheses is read as chords only', () {
    final line = ChordProParser.parse('([E] [G#m] [B2])').single as ChartLine;
    expect(line.chordsOnly, isTrue);
    expect(line.segments.map((s) => s.chord), ['', 'E', 'G#m', 'B2']);
    final lyrics = ChordProParser.parse('[G]Sublime gracia').single;
    expect((lyrics as ChartLine).chordsOnly, isFalse);
  });

  test('a repeated section with only its label gets its lines back', () {
    final items = expandRepeatedSections(
      ChordProParser.parse('[Coro]\n[G]Santo\n\n[Verso]\nHola\n\n[Coro]\n\n[Final]'),
    );
    final titles = items.whereType<ChartSection>().map((s) => s.title);
    expect(titles, ['Coro', 'Verso', 'Coro', 'Final']);
    final afterSecondCoro = items.indexWhere(
      (i) => i is ChartSection && i.title == 'Coro',
      1,
    );
    expect((items[afterSecondCoro + 1] as ChartLine).plainText, 'Santo');
    expect(items.last, isA<ChartSection>());
  });
}
