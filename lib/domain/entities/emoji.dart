/// The groups of the emoji picker, in the order of its tabs.
enum EmojiGroup { smileys, people, nature, food, travel, activities, objects, symbols, flags }

/// One emoji of the picker. [tones] holds the five skin tones, light to dark,
/// or is empty when the emoji has none.
class Emoji {
  final String char;
  final String name;
  final String nameEn;
  final String words;
  final EmojiGroup group;
  final List<String> tones;

  const Emoji({
    required this.char,
    required this.name,
    required this.nameEn,
    required this.words,
    required this.group,
    this.tones = const [],
  });

  bool get hasTones => tones.length == 5;

  /// The emoji in [tone]: 0 is the default yellow, 1–5 light to dark.
  String withTone(int tone) =>
      hasTones && tone >= 1 && tone <= 5 ? tones[tone - 1] : char;
}
