/// WhatsApp formatting: *bold*, _italic_, ~strike~, ```monospace```, `code`,
/// lists with "* " or "- ", numbered with "1. " and quotes with "> ".
enum ChatSpanStyle { plain, bold, italic, strike, mono, code }

enum ChatLineKind { text, bullet, number, quote }

class ChatSpan {
  final String text;
  final ChatSpanStyle style;
  const ChatSpan(this.text, this.style);
}

class ChatLine {
  final ChatLineKind kind;
  final String? marker;
  final List<ChatSpan> spans;
  const ChatLine(this.kind, this.spans, {this.marker});
}

final _inline = RegExp(r'```([^`]+)```|`([^`\n]+)`|\*([^*\n]+)\*|_([^_\n]+)_|~([^~\n]+)~');
const _styles = [ChatSpanStyle.mono, ChatSpanStyle.code, ChatSpanStyle.bold, ChatSpanStyle.italic, ChatSpanStyle.strike];
final _word = RegExp(r'[\p{L}\p{N}]', unicode: true);

/// A formatted piece inside a line: where it starts and ends (markers
/// included), its style and how long its marker is.
typedef ChatFormatMatch = ({int start, int end, ChatSpanStyle style, int mark});

/// A marker only counts when no letter touches it from outside (a*b*c is not bold).
List<ChatFormatMatch> chatFormatMatches(String text) => [
  for (final m in _inline.allMatches(text))
    if (_counts(text, m))
      (
        start: m.start,
        end: m.end,
        style: _styles[_group(m) - 1],
        mark: _group(m) == 1 ? 3 : 1,
      ),
];

int _group(RegExpMatch m) => [for (var i = 1; i <= 5; i++) i].firstWhere((i) => m.group(i) != null);

bool _counts(String text, RegExpMatch m) {
  final inner = m.group(_group(m))!;
  final before = m.start > 0 ? text[m.start - 1] : '';
  final after = m.end < text.length ? text[m.end] : '';
  return inner.trim() == inner && !_word.hasMatch(before) && !_word.hasMatch(after);
}

List<ChatSpan> parseChatSpans(String text) {
  final spans = <ChatSpan>[];
  var last = 0;
  for (final f in chatFormatMatches(text)) {
    if (f.start > last) spans.add(ChatSpan(text.substring(last, f.start), ChatSpanStyle.plain));
    spans.add(ChatSpan(text.substring(f.start + f.mark, f.end - f.mark), f.style));
    last = f.end;
  }
  if (last < text.length) spans.add(ChatSpan(text.substring(last), ChatSpanStyle.plain));
  return spans;
}

final _bullet = RegExp(r'^[*-] (.*)$');
final _number = RegExp(r'^(\d{1,3})\. (.*)$');
final _quote = RegExp(r'^> ?(.*)$');

List<ChatLine> parseChatLines(String text) => [
  for (final line in text.split('\n'))
    if (_bullet.firstMatch(line) case final m?)
      ChatLine(ChatLineKind.bullet, parseChatSpans(m.group(1)!), marker: '•')
    else if (_number.firstMatch(line) case final m?)
      ChatLine(ChatLineKind.number, parseChatSpans(m.group(2)!), marker: '${m.group(1)}.')
    else if (_quote.firstMatch(line) case final m?)
      ChatLine(ChatLineKind.quote, parseChatSpans(m.group(1)!))
    else
      ChatLine(ChatLineKind.text, parseChatSpans(line)),
];

/// The text without markers, for previews and quotes.
String chatPlainText(String text) => parseChatLines(text)
    .map((l) => '${l.marker == null ? '' : '${l.marker} '}${l.spans.map((s) => s.text).join()}')
    .join('\n');

/// Whether the text uses any formatting (plain texts keep their simple widget).
bool hasChatFormatting(String text) =>
    parseChatLines(text).any((l) => l.kind != ChatLineKind.text || l.spans.any((s) => s.style != ChatSpanStyle.plain));
