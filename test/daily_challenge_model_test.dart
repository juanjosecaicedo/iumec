import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/data/models/daily_challenge_model.dart';
import 'package:iumec/domain/entities/daily_challenge.dart';
import 'package:iumec/presentation/providers/daily_challenge_rank_motion.dart';

void main() {
  group('DailyChallengeTodayModel', () {
    final json = {
      'date': '2026-11-27',
      'enabled': true,
      'questions': [
        {
          'id': 10,
          'date': '2026-11-27',
          'number': 1,
          'total': 2,
          'state': 'answered',
          'difficulty': 'easy',
          'points': 10,
          'question': '¿Quién fue el padre de Juan el Bautista?',
          'options': [
            {'id': 1, 'letter': 'A', 'text': 'Zacarías'},
            {'id': 2, 'letter': 'B', 'text': 'José'},
          ],
          'answer': {
            'selected_option_id': 1,
            'correct_option_id': 1,
            'is_correct': true,
            'is_practice': false,
            'points_awarded': 12,
            'bonus_points': 0,
            'explanation': 'Lucas 1',
            'reference': 'Lucas 1:13',
          },
        },
        {
          'id': 11,
          'date': '2026-11-27',
          'number': 2,
          'total': 2,
          'state': 'current',
          'difficulty': 'hard',
          'points': 20,
          'question': '¿Cuántos libros tiene el Nuevo Testamento?',
          'options': [],
          'answer': null,
        },
      ],
      'stats': {'total_points': 245, 'current_streak': 6, 'best_streak': 14},
      'settings': {'max_per_day': 3, 'ranking_visible': false, 'past_mode': 'hidden'},
    };

    test('parses questions, answer, stats and settings', () {
      final today = DailyChallengeTodayModel.fromJson(json);

      expect(today.enabled, isTrue);
      expect(today.questions, hasLength(2));
      expect(today.answeredCount, 1);
      expect(today.completed, isFalse);
      expect(today.current?.id, 11);
      expect(today.questions.first.state, DailyChallengeQuestionState.answered);
      expect(today.questions.first.answer?.pointsAwarded, 12);
      expect(today.questions.first.optionById(1)?.text, 'Zacarías');
      expect(today.stats.totalPoints, 245);
      expect(today.stats.currentStreak, 6);
      expect(today.settings.maxPerDay, 3);
      expect(today.settings.rankingVisible, isFalse);
      expect(today.settings.practiceEnabled, isFalse);
    });

    test('locked questions arrive without text', () {
      final locked = DailyChallengeQuestionModel.fromJson({
        'id': 12,
        'number': 3,
        'total': 3,
        'state': 'locked',
        'question': null,
        'options': [],
      });

      expect(locked.isLocked, isTrue);
      expect(locked.question, isNull);
      expect(locked.options, isEmpty);
    });
  });

  test('answer result keeps the next question and remaining count', () {
    final result = DailyChallengeAnswerResultModel.fromJson({
      'selected_option_id': 3,
      'correct_option_id': 2,
      'is_correct': false,
      'is_practice': false,
      'points_awarded': 2,
      'bonus_points': 0,
      'stats': {'total_points': 247, 'current_streak': 7},
      'next_question_id': 11,
      'remaining_today': 1,
    });

    expect(result.answer.isCorrect, isFalse);
    expect(result.answer.correctOptionId, 2);
    expect(result.stats.currentStreak, 7);
    expect(result.nextQuestionId, 11);
    expect(result.remainingToday, 1);
  });

  test('ranking marks the member and reads meta', () {
    final ranking = DailyChallengeRankingModel.fromJson({
      'data': [
        {'rank': 1, 'display_name': 'Carlos R.', 'points': 312, 'is_me': false},
        {'rank': 2, 'display_name': 'Rosa M.', 'points': 257, 'is_me': true},
      ],
      'meta': {
        'period': 'week',
        'church_name': 'IUMEC Central',
        'me': {'rank': 2, 'display_name': 'Rosa M.', 'points': 257, 'is_me': true},
      },
    });

    expect(ranking.period, 'week');
    expect(ranking.entries.where((e) => e.isMe), hasLength(1));
    expect(ranking.me?.rank, 2);
    expect(ranking.churchName, 'IUMEC Central');
  });

  test('ranking reads the board and how the member moved', () {
    Map<String, dynamic> row(int rank, String name, int points, {bool me = false}) =>
        {'rank': rank, 'display_name': name, 'points': points, 'current_streak': 2, 'is_me': me};
    final ranking = DailyChallengeRankingModel.fromJson({
      'data': [row(1, 'Ana P.', 90)],
      'meta': {
        'period': 'week',
        'scope': 'network',
        'players': 12,
        'hidden': false,
        'resets_at': '2026-12-21T00:00:00-05:00',
        'previous': {'rank': 5, 'points': 40},
        'podium': [row(1, 'Ana P.', 90), row(2, 'Luis V.', 80), row(3, 'Sara L.', 75)],
        'around': [row(2, 'Luis V.', 80), row(3, 'Sara L.', 75), row(4, 'Rosa M.', 70, me: true), row(5, 'Pablo E.', 60)],
      },
    });

    expect(ranking.players, 12);
    expect(ranking.isNetwork, isTrue);
    expect(ranking.resetsAt, isNotNull);
    expect(ranking.podium, hasLength(3));
    expect(ranking.mine?.rank, 4);
    expect(ranking.mine?.initials, 'RM');

    final motion = ChallengeRankMotion.of(ranking)!;
    expect(motion.rose, isTrue);
    expect(motion.places, 1);
    expect(motion.pointsGained, 30);
    expect(motion.otherName, 'Pablo E.');
    expect(motion.fromRankOf(ranking.around[3]), 4);
  });
}
