/// Short names for a section's badge, as chord apps show them.
const _families = <(String, String)>[
  (r'^(intro|introducci[oó]n)', 'IN'),
  (r'^pre[\s-]?(coro|estribillo|chorus)', 'PC'),
  (r'^post[\s-]?(coro|chorus)', 'PO'),
  (r'^(verso|verse|estrofa)', 'V'),
  (r'^(coro|estribillo|chorus|refr[aá]n)', 'C'),
  (r'^(puente|bridge)', 'P'),
  (r'^(interludio|interlude|intermedio)', 'IT'),
  (r'^instrumental', 'I'),
  (r'^solo', 'S'),
  (r'^(final|outro|coda|ending)', 'F'),
  (r'^tag', 'T'),
  (r'^tab', 'TB'),
  (r'^primera\s+parte', '1P'),
  (r'^segunda\s+parte', '2P'),
  (r'^tercera\s+parte', '3P'),
];

/// "Verso 2" → "V2", "Estribillo" → "C", "Pre-coro" → "PC",
/// "Coro (variación)" → "C′". Unknown names use their initials.
String sectionAbbr(String name) {
  final clean = name.trim();
  final variation = RegExp(r'\(.*\)\s*$').hasMatch(clean);
  final base = clean.replaceAll(RegExp(r'\s*\(.*\)\s*$'), '');
  final number = RegExp(r'(\d+)\s*$').firstMatch(base)?.group(1) ?? '';
  String? family;
  for (final (pattern, abbr) in _families) {
    if (RegExp(pattern, caseSensitive: false).hasMatch(base)) {
      family = abbr;
      break;
    }
  }
  final letters = family ??
      base
          .replaceAll(RegExp(r'\d+\s*$'), '')
          .split(RegExp(r'[\s-]+'))
          .where((w) => w.isNotEmpty)
          .take(2)
          .map((w) => w[0].toUpperCase())
          .join();
  final ordinal = family != null && RegExp(r'^\dP$').hasMatch(family);
  final abbr = '${letters.isEmpty ? '?' : letters}${ordinal ? '' : number}';
  return variation ? '$abbr′' : abbr;
}
