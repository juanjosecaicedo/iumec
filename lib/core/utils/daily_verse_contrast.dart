import 'dart:math' as math;

/// WCAG contrast between two hex colours, rounded to two decimals; null when
/// a colour is not a valid hex. Same formula as the web form.
double? dailyVerseContrastRatio(String hexA, String hexB) {
  final a = _rgb(hexA);
  final b = _rgb(hexB);
  if (a == null || b == null) return null;
  final la = _luminance(a);
  final lb = _luminance(b);
  final ratio = (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
  return (ratio * 100).round() / 100;
}

/// The verse's lowest contrast: against the background, and against the
/// gradient's end too when there is one.
double? dailyVerseThemeContrast({
  required String textColor,
  required String backgroundColor,
  required bool gradient,
  String? gradientEnd,
}) {
  final primary = dailyVerseContrastRatio(textColor, backgroundColor);
  if (primary == null) return null;
  if (!gradient || gradientEnd == null) return primary;
  final secondary = dailyVerseContrastRatio(textColor, gradientEnd);
  return secondary == null ? primary : math.min(primary, secondary);
}

bool isValidHexColor(String hex) => _rgb(hex) != null;

List<int>? _rgb(String hex) {
  var clean = hex.replaceAll('#', '').trim();
  if (clean.length == 3) clean = clean.split('').map((c) => '$c$c').join();
  if (!RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(clean)) return null;
  return [
    for (var i = 0; i < 6; i += 2) int.parse(clean.substring(i, i + 2), radix: 16),
  ];
}

double _luminance(List<int> rgb) {
  final c = rgb.map((v) {
    final s = v / 255;
    return s <= 0.03928 ? s / 12.92 : math.pow((s + 0.055) / 1.055, 2.4).toDouble();
  }).toList();
  return 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2];
}
