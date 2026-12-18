/// What the member's emoji picker remembers on the device: the emojis used
/// most recently (as sent, tone included) and the tone chosen for each emoji.
class EmojiPreferences {
  static const maxRecent = 32;

  final List<String> recent;
  final Map<String, int> tones;

  const EmojiPreferences({this.recent = const [], this.tones = const {}});

  /// Puts [char] first among the recent emojis.
  EmojiPreferences used(String char) => EmojiPreferences(
    recent: [char, ...recent.where((c) => c != char)].take(maxRecent).toList(),
    tones: tones,
  );

  /// Remembers [tone] for the emoji [base] (0 forgets it).
  EmojiPreferences withTone(String base, int tone) => EmojiPreferences(
    recent: recent,
    tones: {...tones, base: tone}..removeWhere((_, t) => t == 0),
  );
}
