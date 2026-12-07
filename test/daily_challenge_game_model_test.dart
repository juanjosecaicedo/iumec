import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/data/models/daily_challenge_groups_model.dart';
import 'package:iumec/data/models/daily_challenge_league_model.dart';
import 'package:iumec/data/models/daily_challenge_model.dart';
import 'package:iumec/domain/entities/daily_challenge_progress.dart';

void main() {
  group('ChallengeGroupsModel.progress', () {
    final json = {
      'streak': {
        'current': 12,
        'best': 21,
        'freezes': 1,
        'freezes_max': 2,
        'freezes_enabled': true,
        'freeze_every': 7,
        'last_freeze_used_on': '2026-12-02',
        'next_milestone': {'days': 14, 'remaining': 2},
        'week': [
          {'date': '2026-12-01', 'state': 'answered'},
          {'date': '2026-12-02', 'state': 'frozen'},
        ],
      },
      'missions': {
        'enabled': true,
        'daily': [
          {'id': 5, 'metric': 'answer', 'title': 'Responde 3 preguntas', 'frequency': 'daily', 'progress': 1, 'goal': 3, 'reward_points': 5, 'reward_freeze': false, 'completed': false},
        ],
        'weekly': [],
        'chest': {'points': 10, 'completed': 0, 'total': 1, 'opened': false},
      },
      'league': {'enabled': true, 'joined': true, 'division': 4, 'division_name': 'Olivo', 'rank': 4, 'total': 28, 'zone': 'promote', 'ends_at': '2026-12-13T23:59:59-05:00', 'previous': null},
      'group': {'id': 3, 'name': 'Reto de diciembre', 'group_name': 'Célula Betania', 'rank': 2, 'total': 6, 'answered_today': 8, 'members_count': 11},
      'badges': {'enabled': true, 'earned': 3, 'total_levels': 30, 'next': {'badge': 'correct', 'name': 'Sabio', 'level': 3, 'remaining': 12}},
    };

    test('reads streak, missions, league, cell and badges', () {
      final progress = ChallengeGroupsModel.progress(json);

      expect(progress.streak.current, 12);
      expect(progress.streak.freezes, 1);
      expect(progress.streak.nextMilestoneRemaining, 2);
      expect(progress.streak.week.last.state, 'frozen');
      expect(progress.missions.daily.single.ratio, closeTo(1 / 3, 0.001));
      expect(progress.league.zone, 'promote');
      expect(progress.league.previous, isNull);
      expect(progress.group?.groupName, 'Célula Betania');
      expect(progress.badges.nextRemaining, 12);
    });
  });

  test('league rows mark the member and keep last week\'s result', () {
    final league = ChallengeLeagueModel.fromJson({
      'enabled': true,
      'joined': true,
      'division': 2,
      'division_name': 'Brote',
      'divisions': ['Semilla', 'Brote', 'Espiga', 'Olivo', 'Cedro', 'Corona'],
      'rows': [
        {'rank': 1, 'display_name': 'Rosa M.', 'points': 32, 'zone': 'promote', 'is_me': true},
        {'rank': 2, 'display_name': 'Participante', 'points': 2, 'zone': null, 'is_me': false},
      ],
      'previous': {'week_start': '2026-11-30', 'week_end': '2026-12-06', 'result': 'promoted', 'from_division': 'Semilla', 'to_division': 'Brote', 'position': 1, 'points': 32},
    });

    expect(league.rank, 1);
    expect(league.total, 2);
    expect(league.zone, 'promote');
    expect(league.divisions, hasLength(6));
    expect(league.previous?.toDivision, 'Brote');
  });

  test('the answer result carries the events to celebrate', () {
    final result = DailyChallengeAnswerResultModel.fromJson({
      'selected_option_id': 2,
      'correct_option_id': 2,
      'is_correct': true,
      'is_practice': false,
      'points_awarded': 22,
      'bonus_points': 10,
      'stats': {'total_points': 52, 'current_streak': 7, 'streak_freezes': 1},
      'events': [
        {'type': 'streak_bonus', 'points': 10},
        {'type': 'freeze_earned', 'freezes': 1},
        {'type': 'streak_milestone', 'days': 7},
        {'type': 'badge', 'badge': 'streak', 'level': 1, 'name': 'Constante'},
      ],
    });

    expect(result.events, hasLength(4));
    expect(result.stats.streakFreezes, 1);
    expect(result.events.where((e) => e.isBig).map((e) => e.type), [ChallengeEvent.milestone, ChallengeEvent.badgeEarned]);
  });
}
