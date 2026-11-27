/// States a question of the day can be in, from the member's point of view.
enum DailyChallengeQuestionState { answered, current, locked }

class DailyChallengeOption {
  final int id;
  final String letter;
  final String text;

  const DailyChallengeOption({
    required this.id,
    required this.letter,
    required this.text,
  });
}

/// The member's answer to a question, revealed by the server only after answering.
class DailyChallengeAnswer {
  final int selectedOptionId;
  final int? correctOptionId;
  final bool isCorrect;
  final bool isPractice;
  final int pointsAwarded;
  final int bonusPoints;
  final String? explanation;
  final String? reference;

  const DailyChallengeAnswer({
    required this.selectedOptionId,
    this.correctOptionId,
    required this.isCorrect,
    required this.isPractice,
    required this.pointsAwarded,
    this.bonusPoints = 0,
    this.explanation,
    this.reference,
  });
}

class DailyChallengeQuestion {
  final int id;
  final DateTime date;
  final int number;
  final int total;
  final DailyChallengeQuestionState state;
  final String difficulty;
  final int points;

  /// Null while the question is locked.
  final String? question;
  final List<DailyChallengeOption> options;
  final DailyChallengeAnswer? answer;

  const DailyChallengeQuestion({
    required this.id,
    required this.date,
    required this.number,
    required this.total,
    required this.state,
    required this.difficulty,
    required this.points,
    this.question,
    this.options = const [],
    this.answer,
  });

  bool get isAnswered => state == DailyChallengeQuestionState.answered;
  bool get isCurrent => state == DailyChallengeQuestionState.current;
  bool get isLocked => state == DailyChallengeQuestionState.locked;

  DailyChallengeOption? optionById(int? id) {
    for (final option in options) {
      if (option.id == id) return option;
    }
    return null;
  }
}
