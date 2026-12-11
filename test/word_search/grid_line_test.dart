import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/core/utils/grid_line.dart';
import 'package:iumec/domain/entities/word_search_play.dart';

void main() {
  group('gridLine', () {
    test('follows rows, columns and diagonals both ways', () {
      expect(gridLine(const GridCell(0, 0), const GridCell(0, 3)), [
        const GridCell(0, 0), const GridCell(0, 1), const GridCell(0, 2), const GridCell(0, 3),
      ]);
      expect(gridLine(const GridCell(3, 3), const GridCell(1, 1)), [
        const GridCell(3, 3), const GridCell(2, 2), const GridCell(1, 1),
      ]);
      expect(gridLine(const GridCell(4, 0), const GridCell(2, 2))!.length, 3);
    });

    test('is null when the cells are not in line', () {
      expect(gridLine(const GridCell(0, 0), const GridCell(1, 2)), isNull);
    });
  });

  group('snapLine', () {
    test('snaps a near-horizontal drag to its row', () {
      expect(snapLine(const GridCell(2, 0), const GridCell(3, 6), 10), const GridCell(2, 6));
    });

    test('snaps a rough diagonal to the diagonal', () {
      expect(snapLine(const GridCell(0, 0), const GridCell(4, 5), 10), const GridCell(4, 4));
    });

    test('stays inside the grid', () {
      expect(snapLine(const GridCell(0, 0), const GridCell(0, 12), 10), const GridCell(0, 9));
    });
  });
}
