/// A piece of a passage before answering: text, or a numbered blank.
class PassageSegment {
  final String? text;

  /// Index of the blank (0, 1, 2…), null for text.
  final int? blank;

  /// Punctuation that follows a blank ("," "."), shown without a space.
  final bool attached;

  /// First letter of the hidden word, on hard difficulty.
  final String? hint;

  /// Letters of the hidden word, to size the blank.
  final int length;

  const PassageSegment({this.text, this.blank, this.attached = false, this.hint, this.length = 0});

  bool get isBlank => blank != null;
}

/// A passage to complete: its segments and, except on hard, the word bank.
class DailyChallengePassage {
  final String? reference;
  final String? version;
  final List<PassageSegment> segments;
  final int blanks;

  /// 'bank' (tap words) or 'type' (write each word).
  final String mode;
  final List<String> bank;
  final int pointsPerWord;
  final int perfectBonus;

  const DailyChallengePassage({
    this.reference,
    this.version,
    required this.segments,
    required this.blanks,
    required this.mode,
    this.bank = const [],
    this.pointsPerWord = 0,
    this.perfectBonus = 0,
  });

  bool get typing => mode == 'type';

  /// "Juan 3:16 · Reina-Valera 1909"
  String get source => [reference, version].whereType<String>().where((s) => s.isNotEmpty).join(' · ');
}

/// The member's words for a passage and the right ones, revealed after answering.
class DailyChallengePassageAnswer {
  final String text;
  final List<int> blankIndexes;
  final List<String> given;
  final List<String> expected;
  final List<bool> results;
  final int correctBlanks;
  final int totalBlanks;

  const DailyChallengePassageAnswer({
    required this.text,
    required this.blankIndexes,
    required this.given,
    required this.expected,
    required this.results,
    required this.correctBlanks,
    required this.totalBlanks,
  });

  bool get perfect => totalBlanks > 0 && correctBlanks == totalBlanks;
}
