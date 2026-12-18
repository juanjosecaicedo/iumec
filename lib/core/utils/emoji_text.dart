import 'package:flutter/widgets.dart';

const _accents = {
  'á': 'a', 'à': 'a', 'ä': 'a', 'â': 'a', 'ã': 'a', 'é': 'e', 'è': 'e',
  'ë': 'e', 'ê': 'e', 'í': 'i', 'ì': 'i', 'ï': 'i', 'î': 'i', 'ó': 'o',
  'ò': 'o', 'ö': 'o', 'ô': 'o', 'õ': 'o', 'ú': 'u', 'ù': 'u', 'ü': 'u',
  'û': 'u', 'ñ': 'n', 'ç': 'c',
};

/// [text] in lower case, without accents and with single spaces, as the emoji
/// catalog keeps its search words.
String plainText(String text) => text
    .toLowerCase()
    .split('')
    .map((c) => _accents[c] ?? c)
    .join()
    .split(RegExp(r'\s+'))
    .where((w) => w.isNotEmpty)
    .join(' ');

bool _isEmojiRune(int r) =>
    (r >= 0x1F000 && r <= 0x1FAFF) ||
    (r >= 0x2190 && r <= 0x2BFF) ||
    (r >= 0xE0020 && r <= 0xE007F) ||
    const {0x00A9, 0x00AE, 0x200D, 0x203C, 0x2049, 0x20E3, 0x2122, 0x2139,
      0x24C2, 0x3030, 0x303D, 0x3297, 0x3299, 0xFE0F}.contains(r);

/// Whether [text] is only emojis, at most [max] of them, so the chat can show
/// them large and without a bubble, as messaging apps do.
bool isOnlyEmojis(String text, {int max = 3}) {
  final chars = text.characters.where((c) => c.trim().isNotEmpty).toList();
  if (chars.isEmpty || chars.length > max) return false;
  return chars.every((c) => c.runes.every(_isEmojiRune));
}

/// Writes [insert] where the cursor of [controller] is (replacing a selection),
/// or at the end when the field has no cursor yet.
void insertAtCursor(TextEditingController controller, String insert) {
  final value = controller.value;
  final text = value.text;
  final sel = value.selection;
  final start = sel.isValid ? sel.start : text.length;
  final end = sel.isValid ? sel.end : text.length;
  controller.value = TextEditingValue(
    text: text.replaceRange(start, end, insert),
    selection: TextSelection.collapsed(offset: start + insert.length),
  );
}

/// Deletes the selection, or the whole character (an emoji too) before the cursor.
void deleteBeforeCursor(TextEditingController controller) {
  final value = controller.value;
  final text = value.text;
  final sel = value.selection;
  final end = sel.isValid ? sel.end : text.length;
  var start = sel.isValid ? sel.start : text.length;
  if (start == end) {
    if (end == 0) return;
    final before = text.substring(0, end).characters;
    start = end - before.last.length;
  }
  controller.value = TextEditingValue(
    text: text.replaceRange(start, end, ''),
    selection: TextSelection.collapsed(offset: start),
  );
}
