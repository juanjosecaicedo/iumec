import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/data/models/course_assessment_model.dart';
import 'package:iumec/data/models/course_model.dart';
import 'package:iumec/data/models/lesson_comment_model.dart';

void main() {
  group('Course evaluations', () {
    test('lesson carries its evaluation and comment count', () {
      final course = CourseModel.fromJson({
        'id': '2',
        'attributes': {
          'name': 'Teoría musical',
          'level': 'basic',
          'status': 'active',
          'grade': 85.5,
          'final_assessment': {'id': 9, 'is_final': true, 'title': 'Final', 'can_start': false, 'block_reason': 'lessons_pending'},
          'lessons': [
            {
              'id': '5',
              'attributes': {
                'name': 'Introducción',
                'order': 1,
                'course_id': 2,
                'comments_count': 3,
                'assessment': {'id': 7, 'title': 'Quiz', 'questions_count': 4, 'passing_score': 70, 'passed': true, 'best_score': 100},
              },
            },
          ],
        },
      });

      expect(course.grade, 85.5);
      expect(course.finalAssessment?.isLocked, isTrue);
      expect(course.lessons.first.commentsCount, 3);
      expect(course.lessons.first.assessment?.passed, isTrue);
      expect(course.lessons.first.assessment?.bestScore, 100);
    });

    test('result keeps the review only when answers are revealed', () {
      final result = AssessmentResultModel.fromJson({
        'id': 1,
        'course_assessment_id': 7,
        'score': 50,
        'passed': false,
        'correct_count': 1,
        'questions_count': 2,
        'can_retry': true,
        'answers_revealed': true,
        'assessment': {'title': 'Quiz', 'passing_score': 70},
        'review': [
          {
            'question_id': 3,
            'number': 1,
            'prompt': '¿Cuántas notas?',
            'is_correct': false,
            'selected_option_id': 11,
            'correct_option_id': 10,
            'options': [
              {'id': 10, 'letter': 'A', 'text': 'Siete'},
              {'id': 11, 'letter': 'B', 'text': 'Cinco'},
            ],
          },
        ],
      });

      expect(result.passingScore, 70);
      expect(result.review.single.options.length, 2);
      expect(result.review.single.correctOptionId, 10);
    });
  });

  test('comment threads parse their replies and author role', () {
    final comment = LessonCommentModel.fromJson({
      'id': 14,
      'course_lesson_id': 5,
      'type': 'question',
      'body': '¿Qué es un intervalo?',
      'author': {
        'member_id': 1,
        'name': 'Rosa Prueba',
        'initials': 'RP',
        'avatar_url': 'https://example.test/avatars/rosa.png',
        'avatar_color': '#10B981',
        'role': 'member',
      },
      'is_resolved': true,
      'accepted_reply_id': 15,
      'replies': [
        {
          'id': 15,
          'course_lesson_id': 5,
          'parent_id': 14,
          'body': 'La distancia entre dos notas.',
          'author': {'member_id': 2, 'name': 'Juan Tutor', 'initials': 'JT', 'role': 'tutor'},
        },
      ],
    });

    expect(comment.isQuestion, isTrue);
    expect(comment.repliesCount, 1);
    expect(comment.author.avatarUrl, 'https://example.test/avatars/rosa.png');
    expect(comment.author.avatarColor, '#10B981');
    expect(comment.replies.single.author.isTutor, isTrue);
    expect(comment.replies.single.isRoot, isFalse);
  });
}
