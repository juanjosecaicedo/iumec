import '../../domain/entities/word_search_play.dart';

/// Cells from [a] to [b] when they share a row, a column or a diagonal; null
/// otherwise. Used to turn a drag on the word search grid into a word.
List<GridCell>? gridLine(GridCell a, GridCell b) {
  final dr = b.row - a.row;
  final dc = b.col - a.col;
  if (dr != 0 && dc != 0 && dr.abs() != dc.abs()) return null;
  final steps = dr.abs() > dc.abs() ? dr.abs() : dc.abs();
  final sr = dr.sign;
  final sc = dc.sign;
  return [for (var i = 0; i <= steps; i++) GridCell(a.row + sr * i, a.col + sc * i)];
}

/// The end cell nearest to [to] that keeps a straight line from [from]: drags
/// snap to the closest of the eight directions.
GridCell snapLine(GridCell from, GridCell to, int size) {
  final dr = to.row - from.row;
  final dc = to.col - from.col;
  final adr = dr.abs();
  final adc = dc.abs();
  GridCell end;
  if (adr == 0 || adc == 0 || adr == adc) {
    end = to;
  } else if (adr > adc * 2) {
    end = GridCell(to.row, from.col);
  } else if (adc > adr * 2) {
    end = GridCell(from.row, to.col);
  } else {
    final n = adr > adc ? adc : adr;
    end = GridCell(from.row + dr.sign * n, from.col + dc.sign * n);
  }
  return GridCell(end.row.clamp(0, size - 1).toInt(), end.col.clamp(0, size - 1).toInt());
}
