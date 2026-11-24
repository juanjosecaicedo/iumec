/// Lightweight markup used by the mobile summary editor, converted to the
/// HTML allowed by the API (and back when editing):
///   **bold**  _italic_  [text](https://link)
///   "# " heading · "- " bullet · "1. " numbered · "> " quote
///   blank line = new paragraph.
library;

String _esc(String s) =>
    s.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;');

String _inline(String line) => _esc(line)
    .replaceAllMapped(RegExp(r'\*\*(.+?)\*\*'), (m) => '<strong>${m[1]}</strong>')
    .replaceAllMapped(RegExp(r'(^|\W)_(.+?)_(?=\W|$)'), (m) => '${m[1]}<em>${m[2]}</em>')
    .replaceAllMapped(
      RegExp(r'\[([^\]]+)\]\((https?://[^\s)]+)\)'),
      (m) => '<a href="${m[2]}">${m[1]}</a>',
    );

/// Converts editor markup to HTML. Returns null when there is no text.
String? summaryMarkupToHtml(String markup) {
  final out = StringBuffer();
  final paragraph = <String>[];
  String? list; // 'ul' | 'ol'

  void flushParagraph() {
    if (paragraph.isNotEmpty) out.write('<p>${paragraph.join('<br>')}</p>');
    paragraph.clear();
  }

  void closeList() {
    if (list != null) out.write('</$list>');
    list = null;
  }

  for (final raw in markup.split('\n')) {
    final line = raw.trimRight();
    final bullet = RegExp(r'^\s*[-•]\s+(.*)$').firstMatch(line);
    final numbered = RegExp(r'^\s*\d+[.)]\s+(.*)$').firstMatch(line);
    final item = bullet ?? numbered;
    if (item != null) {
      flushParagraph();
      final type = bullet != null ? 'ul' : 'ol';
      if (list != type) {
        closeList();
        out.write('<$type>');
        list = type;
      }
      out.write('<li>${_inline(item[1]!)}</li>');
      continue;
    }
    closeList();
    if (line.trim().isEmpty) {
      flushParagraph();
    } else if (line.startsWith('# ')) {
      flushParagraph();
      out.write('<h3>${_inline(line.substring(2).trim())}</h3>');
    } else if (line.startsWith('> ')) {
      flushParagraph();
      out.write('<blockquote><p>${_inline(line.substring(2).trim())}</p></blockquote>');
    } else {
      paragraph.add(_inline(line.trim()));
    }
  }
  flushParagraph();
  closeList();
  final html = out.toString();
  return html.replaceAll(RegExp(r'<[^>]*>'), '').trim().isEmpty ? null : html;
}

/// Best-effort conversion of stored summary HTML back to editor markup.
String summaryHtmlToMarkup(String? html) {
  if (html == null || html.trim().isEmpty) return '';
  var s = html.replaceAll(RegExp(r'\r?\n'), ' ');
  String sub(String pattern, String Function(Match m) fn) =>
      s = s.replaceAllMapped(RegExp(pattern, caseSensitive: false, dotAll: true), fn);

  sub(r'<br\s*/?>', (_) => '\n');
  sub(r'<(strong|b)>(.*?)</\1>', (m) => '**${m[2]}**');
  sub(r'<(em|i)>(.*?)</\1>', (m) => '_${m[2]}_');
  sub(r'<a [^>]*href="([^"]+)"[^>]*>(.*?)</a>', (m) => '[${m[2]}](${m[1]})');
  sub(r'<ol[^>]*>(.*?)</ol>', (m) => '${m[1]!.replaceAll(RegExp(r'<li[^>]*>'), '1. ').replaceAll('</li>', '\n')}\n');
  sub(r'<ul[^>]*>(.*?)</ul>', (m) => '${m[1]!.replaceAll(RegExp(r'<li[^>]*>'), '- ').replaceAll('</li>', '\n')}\n');
  sub(r'<blockquote[^>]*>(.*?)</blockquote>', (m) => '> ${m[1]!.replaceAll(RegExp(r'<[^>]*>'), ' ').trim()}\n\n');
  sub(r'<h[1-6][^>]*>(.*?)</h[1-6]>', (m) => '# ${m[1]}\n\n');
  sub(r'<p[^>]*>(.*?)</p>', (m) => '${m[1]}\n\n');
  s = s
      .replaceAll(RegExp(r'<[^>]*>'), '')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll('&amp;', '&');
  return s.replaceAll(RegExp(r'[ \t]+\n'), '\n').replaceAll(RegExp(r'\n{3,}'), '\n\n').trim();
}
