/// How a member is doing on one evaluation (a lesson quiz or the final exam).
class AssessmentSummary {
  final int id;
  final int? courseLessonId;
  final bool isFinal;
  final String title;
  final String? description;
  final int questionsCount;
  final int passingScore;
  final int maxAttempts;
  final int? timeLimitMinutes;
  final bool isRequired;
  final int attemptsUsed;
  final int attemptsLeft;
  final double? bestScore;
  final bool passed;
  final int? lastAttemptId;
  final int? inProgressAttemptId;
  final bool canStart;

  /// lesson_pending, lessons_pending, already_passed, no_attempts_left, no_questions.
  final String? blockReason;

  const AssessmentSummary({
    required this.id,
    this.courseLessonId,
    this.isFinal = false,
    required this.title,
    this.description,
    this.questionsCount = 0,
    this.passingScore = 70,
    this.maxAttempts = 1,
    this.timeLimitMinutes,
    this.isRequired = true,
    this.attemptsUsed = 0,
    this.attemptsLeft = 0,
    this.bestScore,
    this.passed = false,
    this.lastAttemptId,
    this.inProgressAttemptId,
    this.canStart = false,
    this.blockReason,
  });

  bool get isRunning => inProgressAttemptId != null;
  bool get isLocked => blockReason == 'lesson_pending' || blockReason == 'lessons_pending';
  bool get isExhausted => !passed && blockReason == 'no_attempts_left';
}

class AssessmentOption {
  final int id;
  final String letter;
  final String text;

  const AssessmentOption({required this.id, required this.letter, required this.text});
}

class AssessmentQuestion {
  final int id;
  final int number;
  final String prompt;
  final int points;
  final List<AssessmentOption> options;

  const AssessmentQuestion({
    required this.id,
    required this.number,
    required this.prompt,
    this.points = 1,
    this.options = const [],
  });
}

/// An attempt in progress: its questions (never the answers) and its clock.
class AssessmentAttempt {
  final int id;
  final int assessmentId;
  final String title;
  final int attemptNumber;
  final DateTime? expiresAt;
  final int? remainingSeconds;
  final List<AssessmentQuestion> questions;

  const AssessmentAttempt({
    required this.id,
    required this.assessmentId,
    required this.title,
    this.attemptNumber = 1,
    this.expiresAt,
    this.remainingSeconds,
    this.questions = const [],
  });

  bool get isTimed => remainingSeconds != null;
}

class AssessmentReviewItem {
  final int questionId;
  final int number;
  final String prompt;
  final String? explanation;
  final bool isCorrect;
  final int? selectedOptionId;
  final int? correctOptionId;
  final List<AssessmentOption> options;

  const AssessmentReviewItem({
    required this.questionId,
    required this.number,
    required this.prompt,
    this.explanation,
    required this.isCorrect,
    this.selectedOptionId,
    this.correctOptionId,
    this.options = const [],
  });
}

/// The grade of a submitted attempt, with the review when the course allows it.
class AssessmentResult {
  final int id;
  final int assessmentId;
  final String title;
  final int attemptNumber;
  final double score;
  final bool passed;
  final int passingScore;
  final int correctCount;
  final int questionsCount;
  final int attemptsLeft;
  final bool canRetry;
  final bool answersRevealed;
  final List<AssessmentReviewItem> review;

  const AssessmentResult({
    required this.id,
    required this.assessmentId,
    required this.title,
    this.attemptNumber = 1,
    required this.score,
    required this.passed,
    this.passingScore = 70,
    this.correctCount = 0,
    this.questionsCount = 0,
    this.attemptsLeft = 0,
    this.canRetry = false,
    this.answersRevealed = false,
    this.review = const [],
  });
}
