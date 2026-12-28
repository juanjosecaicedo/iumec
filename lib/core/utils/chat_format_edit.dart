import 'package:flutter/services.dart';

/// The tools of the format bar: WhatsApp markers around the selection,
/// or a list or quote at the start of the selected lines.
enum ChatFormatTool {
  bold('*'),
  italic('_'),
  strike('~'),
  code('`'),
  bullet('- '),
  number('1. '),
  quote('> ');

  final String mark;
  const ChatFormatTool(this.mark);

  bool get isLine => index >= ChatFormatTool.bullet.index;
}

/// Whether the selection already has [tool] (its markers touch it, or every
/// selected line starts with it).
bool chatFormatActive(TextEditingValue value, ChatFormatTool tool) {
  final sel = value.selection;
  if (!sel.isValid) return false;
  final text = value.text;
  if (tool.isLine) {
    final lines = _lines(text, sel);
    return lines.isNotEmpty && lines.every((l) => _prefixOf(text, l, tool) != null);
  }
  final m = tool.mark;
  return sel.start >= m.length &&
      text.startsWith(m, sel.start - m.length) &&
      text.startsWith(m, sel.end);
}

/// Adds [tool] to the selection, or takes it away when it is already there.
TextEditingValue applyChatFormat(TextEditingValue value, ChatFormatTool tool) {
  final sel = value.selection;
  if (!sel.isValid) return value;
  final text = value.text;
  final on = chatFormatActive(value, tool);
  if (!tool.isLine) {
    final m = tool.mark;
    if (on) {
      final next = text.replaceRange(sel.end, sel.end + m.length, '').replaceRange(sel.start - m.length, sel.start, '');
      return TextEditingValue(text: next, selection: TextSelection(baseOffset: sel.start - m.length, extentOffset: sel.end - m.length));
    }
    final next = text.replaceRange(sel.start, sel.end, '$m${sel.textInside(text)}$m');
    return TextEditingValue(text: next, selection: TextSelection(baseOffset: sel.start + m.length, extentOffset: sel.end + m.length));
  }
  var out = text;
  var shift = 0;
  var number = 1;
  for (final start in _lines(text, sel)) {
    final at = start + shift;
    if (on) {
      final old = _prefixOf(text, start, tool)!;
      out = out.replaceRange(at, at + old.length, '');
      shift -= old.length;
    } else {
      final mark = tool == ChatFormatTool.number ? '${number++}. ' : tool.mark;
      out = out.replaceRange(at, at, mark);
      shift += mark.length;
    }
  }
  return TextEditingValue(text: out, selection: TextSelection.collapsed(offset: sel.end + shift));
}

/// The starts of the lines the selection touches.
List<int> _lines(String text, TextSelection sel) {
  final starts = <int>[];
  var start = sel.start == 0 ? 0 : text.lastIndexOf('\n', sel.start - 1) + 1;
  while (true) {
    starts.add(start);
    final end = text.indexOf('\n', start);
    if (end == -1 || end >= sel.end) break;
    start = end + 1;
  }
  return starts;
}

final _numbered = RegExp(r'^\d{1,3}\. ');

String? _prefixOf(String text, int start, ChatFormatTool tool) {
  final rest = text.substring(start);
  if (tool == ChatFormatTool.number) return _numbered.firstMatch(rest)?.group(0);
  if (tool == ChatFormatTool.bullet && rest.startsWith('* ')) return '* ';
  return rest.startsWith(tool.mark) ? tool.mark : null;
}
