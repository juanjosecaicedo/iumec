import 'chordpro_parser.dart';

/// Compact charts from the API keep only the label of a section that was
/// already shown. The reader always sees the whole section, so its lines are
/// copied back under the label from the first time it appeared.
List<ChartItem> expandRepeatedSections(List<ChartItem> items) {
  final bodies = <String, List<ChartItem>>{};
  final result = <ChartItem>[];
  for (var i = 0; i < items.length; i++) {
    final item = items[i];
    result.add(item);
    if (item is! ChartSection) continue;
    final key = item.title.trim().toLowerCase();
    final body = _bodyAfter(items, i);
    if (body.isNotEmpty) {
      bodies.putIfAbsent(key, () => body);
    } else {
      result.addAll(bodies[key] ?? const []);
    }
  }
  return result;
}

/// Items under the header at [at], up to the next header, without the blank
/// lines at the end. Empty when the section has no lines.
List<ChartItem> _bodyAfter(List<ChartItem> items, int at) {
  final body = <ChartItem>[];
  for (final item in items.skip(at + 1)) {
    if (item is ChartSection) break;
    body.add(item);
  }
  while (body.isNotEmpty && body.last is ChartBlank) {
    body.removeLast();
  }
  return body;
}
