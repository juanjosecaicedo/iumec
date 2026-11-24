import 'package:flutter/services.dart';

enum SummaryFormat { bold, italic, heading, bullet, numbered, quote }

/// Applies a markup format to the current selection of the summary editor.
/// Inline formats wrap the selection; block formats prefix the current line.
TextEditingValue applySummaryFormat(TextEditingValue value, SummaryFormat format) {
  final text = value.text;
  final sel = value.selection.isValid
      ? value.selection
      : TextSelection.collapsed(offset: text.length);

  if (format == SummaryFormat.bold || format == SummaryFormat.italic) {
    final mark = format == SummaryFormat.bold ? '**' : '_';
    final selected = sel.textInside(text);
    final replaced = '$mark$selected$mark';
    final newText = sel.textBefore(text) + replaced + sel.textAfter(text);
    final caret = selected.isEmpty
        ? sel.start + mark.length
        : sel.start + replaced.length;
    return TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: caret),
    );
  }

  final prefix = switch (format) {
    SummaryFormat.heading => '# ',
    SummaryFormat.bullet => '- ',
    SummaryFormat.numbered => '1. ',
    _ => '> ',
  };
  final lineStart = text.lastIndexOf('\n', sel.start == 0 ? 0 : sel.start - 1) + 1;
  final start = sel.start == 0 ? 0 : lineStart;
  final newText = text.substring(0, start) + prefix + text.substring(start);
  return TextEditingValue(
    text: newText,
    selection: TextSelection.collapsed(offset: sel.end + prefix.length),
  );
}
