/// Emoji shown for each reaction type returned by the API.
const dailyVerseReactionEmoji = {
  'love': '❤️',
  'pray': '🙏',
  'amen': '🙌',
  'praise': '✨',
};

/// Spanish label (translation key) for each reaction type.
const dailyVerseReactionLabel = {
  'love': 'Me encanta',
  'pray': 'Orando',
  'amen': 'Amén',
  'praise': 'Gloria',
};

/// The verse between quotes, also when it already came with its own.
String quotedVerse(String text) {
  final quoted = RegExp(r'^["“”«](.*)["“”»]$', dotAll: true).firstMatch(text.trim());
  return '“${(quoted?[1] ?? text).trim()}”';
}

/// Compact relative time ("ahora", "5 min", "3 h", "2 d", "24/11").
String dailyVerseRelativeTime(DateTime? date, {DateTime? now, String justNow = 'ahora'}) {
  if (date == null) return '';
  final diff = (now ?? DateTime.now()).difference(date);
  if (diff.inMinutes < 1) return justNow;
  if (diff.inMinutes < 60) return '${diff.inMinutes} min';
  if (diff.inHours < 24) return '${diff.inHours} h';
  if (diff.inDays < 7) return '${diff.inDays} d';
  final d = date.day.toString().padLeft(2, '0');
  final m = date.month.toString().padLeft(2, '0');
  return '$d/$m';
}

/// Initials for avatars ("Ana Ruiz" → "AR").
String dailyVerseInitials(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return '?';
  final first = parts.first[0];
  final last = parts.length > 1 ? parts.last[0] : '';
  return (first + last).toUpperCase();
}

/// Plain-text length of an HTML string.
int htmlTextLength(String? html) => (html ?? '')
    .replaceAll(RegExp(r'<[^>]*>'), ' ')
    .replaceAll(RegExp(r'&[a-zA-Z#0-9]+;'), ' ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim()
    .length;

/// Reading time of the summary story: ~3.5 words per second, never shorter
/// than the configured story duration nor longer than 60 seconds.
int dailyVerseSummarySeconds(String? html, int base) {
  final text = (html ?? '').replaceAll(RegExp(r'<[^>]*>'), ' ');
  final words = text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
  final reading = (words / 3.5).ceil();
  return reading < base ? base : (reading > 60 ? (base > 60 ? base : 60) : reading);
}
