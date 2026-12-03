import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/core/utils/chart_blocks.dart';
import 'package:iumec/core/utils/chordpro_parser.dart';
import 'package:iumec/core/utils/section_abbr.dart';

void main() {
  test('sections get the short names chord apps show', () {
    final abbr = {
      for (final n in [
        'Intro', 'Verso 2', 'Estribillo', 'Pre-coro', 'Puente', 'Interludio',
        'Final', 'Primera Parte', 'Estribillo (variación)', 'Coro 2', 'Llamado final',
      ])
        n: sectionAbbr(n),
    };
    expect(abbr, {
      'Intro': 'IN',
      'Verso 2': 'V2',
      'Estribillo': 'C',
      'Pre-coro': 'PC',
      'Puente': 'P',
      'Interludio': 'IT',
      'Final': 'F',
      'Primera Parte': '1P',
      'Estribillo (variación)': 'C′',
      'Coro 2': 'C2',
      'Llamado final': 'LF',
    });
  });

  test('a chart is grouped into one block per section, without blank lines', () {
    final blocks = chartBlocks(
      ChordProParser.parse('[G]Hola\n\n[Verso 1]\n[G]Santo\n\nEs el\n\n[Coro]\n[C]Amén'),
    );
    expect(blocks.map((b) => b.title), [null, 'Verso 1', 'Coro']);
    expect(blocks.map((b) => b.part), [-1, 0, 1]);
    expect(blocks[1].lines.length, 2);
  });
}
