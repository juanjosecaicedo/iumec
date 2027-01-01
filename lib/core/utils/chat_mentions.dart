import '../../domain/entities/chat_mention.dart';

/// What is typed after an @ at the start or after a space, up to the cursor.
final _atQuery = RegExp(r'(^|\s)@([^\s@]{0,30})$');

/// The @ being typed: where it starts and what it looks for; null if none.
({int start, String query})? chatMentionQuery(String text, int caret) {
  if (caret < 0 || caret > text.length) return null;
  final match = _atQuery.firstMatch(text.substring(0, caret));
  if (match == null) return null;
  final query = match.group(2)!;
  return (start: caret - query.length - 1, query: query);
}

const _accents = {'á': 'a', 'é': 'e', 'í': 'i', 'ó': 'o', 'ú': 'u', 'ü': 'u', 'ñ': 'n'};

/// Without accents or capitals, so «jose» finds «José».
String _fold(String value) => value.toLowerCase().split('').map((c) => _accents[c] ?? c).join();

/// The people whose first or last name starts with [query], as in WhatsApp.
List<ChatMention> matchChatMentions(List<ChatMention> people, String query, {int limit = 6}) {
  final q = _fold(query);
  return people.where((p) => q.isEmpty || _fold(p.name).split(RegExp(r'\s+')).any((w) => w.startsWith(q))).take(limit).toList();
}

/// Puts «@Name » in place of what was typed after the @; returns the new text
/// and where the cursor goes.
({String text, int caret}) insertChatMention(String text, int start, int caret, String name) {
  final inserted = '@$name ';
  return (text: text.replaceRange(start, caret, inserted), caret: start + inserted.length);
}

/// A piece of text, and the person when it is their «@Name».
typedef ChatMentionPiece = ({String text, ChatMention? mention});

/// Splits [text] marking each «@Name» of someone mentioned (longest names first).
List<ChatMentionPiece> splitChatMentions(String text, List<ChatMention> mentions) {
  if (mentions.isEmpty || !text.contains('@')) return [(text: text, mention: null)];
  final byLength = [...mentions]..sort((a, b) => b.name.length.compareTo(a.name.length));
  final pieces = <ChatMentionPiece>[];
  var last = 0;
  var i = text.indexOf('@');
  while (i != -1) {
    final hit = byLength.where((m) => text.startsWith('@${m.name}', i)).firstOrNull;
    if (hit != null) {
      if (i > last) pieces.add((text: text.substring(last, i), mention: null));
      final end = i + hit.name.length + 1;
      pieces.add((text: text.substring(i, end), mention: hit));
      last = end;
      i = text.indexOf('@', end);
    } else {
      i = text.indexOf('@', i + 1);
    }
  }
  if (last < text.length) pieces.add((text: text.substring(last), mention: null));
  return pieces;
}
