import '../../domain/entities/course_assessment.dart';
import 'json_readers.dart';

class AssessmentSummaryModel extends AssessmentSummary {
  const AssessmentSummaryModel({
    required super.id,
    super.courseLessonId,
    super.isFinal,
    required super.title,
    super.description,
    super.questionsCount,
    super.passingScore,
    super.maxAttempts,
    super.timeLimitMinutes,
    super.isRequired,
    super.attemptsUsed,
    super.attemptsLeft,
    super.bestScore,
    super.passed,
    super.lastAttemptId,
    super.inProgressAttemptId,
    super.canStart,
    super.blockReason,
  });

  factory AssessmentSummaryModel.fromJson(Map<String, dynamic> json) => AssessmentSummaryModel(
        id: readInt(json['id']) ?? 0,
        courseLessonId: readInt(json['course_lesson_id']),
        isFinal: readBool(json['is_final']),
        title: readStr(json['title']) ?? '',
        description: readStr(json['description']),
        questionsCount: readInt(json['questions_count']) ?? 0,
        passingScore: readInt(json['passing_score']) ?? 70,
        maxAttempts: readInt(json['max_attempts']) ?? 1,
        timeLimitMinutes: readInt(json['time_limit_minutes']),
        isRequired: readBool(json['is_required'], true),
        attemptsUsed: readInt(json['attempts_used']) ?? 0,
        attemptsLeft: readInt(json['attempts_left']) ?? 0,
        bestScore: readDouble(json['best_score']),
        passed: readBool(json['passed']),
        lastAttemptId: readInt(json['last_attempt_id']),
        inProgressAttemptId: readInt(json['in_progress_attempt_id']),
        canStart: readBool(json['can_start']),
        blockReason: readStr(json['block_reason']),
      );

  static AssessmentSummaryModel? maybe(dynamic json) {
    final map = readMap(json);
    return map == null ? null : AssessmentSummaryModel.fromJson(map);
  }
}

List<AssessmentOption> _options(dynamic raw) => readList(raw)
    .map((o) => AssessmentOption(
          id: readInt(o['id']) ?? 0,
          letter: readStr(o['letter']) ?? '',
          text: readStr(o['text']) ?? '',
        ))
    .toList();

class AssessmentAttemptModel extends AssessmentAttempt {
  const AssessmentAttemptModel({
    required super.id,
    required super.assessmentId,
    required super.title,
    super.attemptNumber,
    super.expiresAt,
    super.remainingSeconds,
    super.questions,
  });

  factory AssessmentAttemptModel.fromJson(Map<String, dynamic> json) => AssessmentAttemptModel(
        id: readInt(json['id']) ?? 0,
        assessmentId: readInt(json['course_assessment_id']) ?? 0,
        title: readStr(readMap(json['assessment'])?['title']) ?? '',
        attemptNumber: readInt(json['attempt_number']) ?? 1,
        expiresAt: readDate(json['expires_at']),
        remainingSeconds: readInt(json['remaining_seconds']),
        questions: readList(json['questions'])
            .map((q) => AssessmentQuestion(
                  id: readInt(q['id']) ?? 0,
                  number: readInt(q['number']) ?? 0,
                  prompt: readStr(q['prompt']) ?? '',
                  points: readInt(q['points']) ?? 1,
                  options: _options(q['options']),
                ))
            .toList(),
      );
}

class AssessmentResultModel extends AssessmentResult {
  const AssessmentResultModel({
    required super.id,
    required super.assessmentId,
    required super.title,
    super.attemptNumber,
    required super.score,
    required super.passed,
    super.passingScore,
    super.correctCount,
    super.questionsCount,
    super.attemptsLeft,
    super.canRetry,
    super.answersRevealed,
    super.review,
  });

  factory AssessmentResultModel.fromJson(Map<String, dynamic> json) {
    final assessment = readMap(json['assessment']);
    return AssessmentResultModel(
      id: readInt(json['id']) ?? 0,
      assessmentId: readInt(json['course_assessment_id']) ?? 0,
      title: readStr(assessment?['title']) ?? '',
      attemptNumber: readInt(json['attempt_number']) ?? 1,
      score: readDouble(json['score']) ?? 0,
      passed: readBool(json['passed']),
      passingScore: readInt(assessment?['passing_score']) ?? 70,
      correctCount: readInt(json['correct_count']) ?? 0,
      questionsCount: readInt(json['questions_count']) ?? 0,
      attemptsLeft: readInt(json['attempts_left']) ?? 0,
      canRetry: readBool(json['can_retry']),
      answersRevealed: readBool(json['answers_revealed']),
      review: readList(json['review'])
          .map((r) => AssessmentReviewItem(
                questionId: readInt(r['question_id']) ?? 0,
                number: readInt(r['number']) ?? 0,
                prompt: readStr(r['prompt']) ?? '',
                explanation: readStr(r['explanation']),
                isCorrect: readBool(r['is_correct']),
                selectedOptionId: readInt(r['selected_option_id']),
                correctOptionId: readInt(r['correct_option_id']),
                options: _options(r['options']),
              ))
          .toList(),
    );
  }
}
