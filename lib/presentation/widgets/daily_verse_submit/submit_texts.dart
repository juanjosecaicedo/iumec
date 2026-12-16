import '../../providers/daily_verse_submit_provider.dart';

/// "Salmos 23:1-3 (RVR1960)" from the form, with the book's name.
String submitReference(DailyVerseSubmitProvider p, {bool withVersion = true}) {
  final d = p.draft;
  final book = p.config.bibleBooks.where((b) => b.value == d.book).map((b) => b.label).firstOrNull ?? d.book;
  if (book.isEmpty) return withVersion ? 'Libro Cap:Vers (${d.version})' : 'Libro Cap:Vers';
  final ref = '$book ${d.chapter.trim()}:${d.verses.trim()}';
  return withVersion ? '$ref (${d.version})' : ref;
}

/// "Juan José Caicedo · IUMEC Guachené Luz y Verdad".
String submitByline(DailyVerseSubmitProvider p) =>
    [p.assignment.memberName, p.assignment.churchName].whereType<String>().where((s) => s.isNotEmpty).join(' · ');
