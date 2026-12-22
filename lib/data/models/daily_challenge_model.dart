import '../../domain/entities/daily_challenge.dart';
import '../../domain/entities/daily_challenge_ranking.dart';
import '../../domain/entities/daily_challenge_summary.dart';
import 'daily_challenge_passage_model.dart';
import 'daily_challenge_progress_model.dart';

int? _toInt(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is num) return v.round();
  return int.tryParse(v.toString());
}

String? _toStr(dynamic v) => v == null ? null : v.toString();

bool _toBool(dynamic v, [bool fallback = false]) {
  if (v is bool) return v;
  if (v is num) return v != 0;
  if (v is String) return v == 'true' || v == '1';
  return fallback;
}

Map<String, dynamic> _map(dynamic v) =>
    v is Map<String, dynamic> ? v : const <String, dynamic>{};

List<dynamic> _list(dynamic v) => v is List<dynamic> ? v : const <dynamic>[];

DateTime _date(dynamic v) =>
    DateTime.tryParse(v?.toString() ?? '') ?? DateTime.now();

DailyChallengeQuestionState _state(dynamic v) => switch (v) {
      'answered' => DailyChallengeQuestionState.answered,
      'locked' => DailyChallengeQuestionState.locked,
      _ => DailyChallengeQuestionState.current,
    };

class DailyChallengeAnswerModel extends DailyChallengeAnswer {
  const DailyChallengeAnswerModel({
    required super.selectedOptionId,
    super.correctOptionId,
    required super.isCorrect,
    required super.isPractice,
    required super.pointsAwarded,
    super.bonusPoints,
    super.explanation,
    super.reference,
    super.passage,
  });

  factory DailyChallengeAnswerModel.fromJson(Map<String, dynamic> json) =>
      DailyChallengeAnswerModel(
        selectedOptionId: _toInt(json['selected_option_id']) ?? 0,
        correctOptionId: _toInt(json['correct_option_id']),
        isCorrect: _toBool(json['is_correct']),
        isPractice: _toBool(json['is_practice']),
        pointsAwarded: _toInt(json['points_awarded']) ?? 0,
        bonusPoints: _toInt(json['bonus_points']) ?? 0,
        explanation: _toStr(json['explanation']),
        reference: _toStr(json['reference']),
        passage: DailyChallengePassageModel.answer(json['passage']),
      );
}

class DailyChallengeQuestionModel extends DailyChallengeQuestion {
  const DailyChallengeQuestionModel({
    required super.id,
    required super.date,
    required super.number,
    required super.total,
    required super.state,
    required super.difficulty,
    required super.points,
    super.type,
    super.passage,
    super.question,
    super.options,
    super.answer,
  });

  factory DailyChallengeQuestionModel.fromJson(Map<String, dynamic> json) {
    final answer = json['answer'];
    return DailyChallengeQuestionModel(
      id: _toInt(json['id']) ?? 0,
      date: _date(json['date']),
      number: _toInt(json['number']) ?? 1,
      total: _toInt(json['total']) ?? 1,
      state: _state(json['state']),
      difficulty: _toStr(json['difficulty']) ?? 'easy',
      points: _toInt(json['points']) ?? 0,
      type: _toStr(json['type']) ?? 'choice',
      passage: DailyChallengePassageModel.passage(json['passage']),
      question: _toStr(json['question']),
      options: _list(json['options'])
          .map((o) => _map(o))
          .map((o) => DailyChallengeOption(
                id: _toInt(o['id']) ?? 0,
                letter: _toStr(o['letter']) ?? '',
                text: _toStr(o['text']) ?? '',
              ))
          .toList(),
      answer: answer is Map<String, dynamic>
          ? DailyChallengeAnswerModel.fromJson(answer)
          : null,
    );
  }
}

class DailyChallengeStatsModel extends DailyChallengeStats {
  const DailyChallengeStatsModel({
    super.totalPoints,
    super.answeredCount,
    super.correctCount,
    super.currentStreak,
    super.bestStreak,
    super.monthRank,
    super.monthRankedMembers,
    super.streakFreezes,
  });

  factory DailyChallengeStatsModel.fromJson(Map<String, dynamic> json) =>
      DailyChallengeStatsModel(
        totalPoints: _toInt(json['total_points']) ?? 0,
        answeredCount: _toInt(json['answered_count']) ?? 0,
        correctCount: _toInt(json['correct_count']) ?? 0,
        currentStreak: _toInt(json['current_streak']) ?? 0,
        bestStreak: _toInt(json['best_streak']) ?? 0,
        monthRank: _toInt(json['month_rank']),
        monthRankedMembers: _toInt(json['month_ranked_members']),
        streakFreezes: _toInt(json['streak_freezes']) ?? 0,
      );
}

class DailyChallengeTodayModel extends DailyChallengeToday {
  const DailyChallengeTodayModel({
    required super.date,
    required super.enabled,
    required super.questions,
    required super.stats,
    required super.settings,
  });

  factory DailyChallengeTodayModel.fromJson(Map<String, dynamic> json) {
    final settings = _map(json['settings']);
    return DailyChallengeTodayModel(
      date: _date(json['date']),
      enabled: _toBool(json['enabled'], true),
      questions: _list(json['questions'])
          .map((q) => DailyChallengeQuestionModel.fromJson(_map(q)))
          .toList(),
      stats: DailyChallengeStatsModel.fromJson(_map(json['stats'])),
      settings: DailyChallengeSettings(
        maxPerDay: _toInt(settings['max_per_day']) ?? 1,
        rankingVisible: _toBool(settings['ranking_visible'], true),
        pastMode: _toStr(settings['past_mode']) ?? 'practice',
      ),
    );
  }
}

class DailyChallengeAnswerResultModel extends DailyChallengeAnswerResult {
  const DailyChallengeAnswerResultModel({
    required super.answer,
    required super.stats,
    super.nextQuestionId,
    super.remainingToday,
    super.events,
  });

  factory DailyChallengeAnswerResultModel.fromJson(Map<String, dynamic> json) =>
      DailyChallengeAnswerResultModel(
        answer: DailyChallengeAnswerModel.fromJson(json),
        stats: DailyChallengeStatsModel.fromJson(_map(json['stats'])),
        nextQuestionId: _toInt(json['next_question_id']),
        remainingToday: _toInt(json['remaining_today']) ?? 0,
        events: ChallengeEventModel.list(json['events']),
      );
}

class DailyChallengeRankingModel extends DailyChallengeRanking {
  const DailyChallengeRankingModel({
    required super.period,
    required super.entries,
    super.me,
    super.churchName,
    super.isNetwork,
    super.players,
    super.hidden,
    super.resetsAt,
    super.previousRank,
    super.previousPoints,
    super.podium,
    super.around,
  });

  static DailyChallengeRankingEntry _entry(Map<String, dynamic> json) =>
      DailyChallengeRankingEntry(
        rank: _toInt(json['rank']) ?? 0,
        displayName: _toStr(json['display_name']) ?? '',
        points: _toInt(json['points']) ?? 0,
        correctCount: _toInt(json['correct_count']) ?? 0,
        currentStreak: _toInt(json['current_streak']) ?? 0,
        isMe: _toBool(json['is_me']),
        churchName: _toStr(json['church_name']),
        avatarUrl: _toStr(json['avatar_url']),
      );

  factory DailyChallengeRankingModel.fromJson(Map<String, dynamic> json) {
    final meta = _map(json['meta']);
    final me = meta['me'];
    final previous = _map(meta['previous']);
    final resets = _toStr(meta['resets_at']);
    List<DailyChallengeRankingEntry> rows(Object? value) => _list(value).map((e) => _entry(_map(e))).toList();
    return DailyChallengeRankingModel(
      period: _toStr(meta['period']) ?? 'month',
      entries: rows(json['data']),
      me: me is Map<String, dynamic> ? _entry(me) : null,
      churchName: _toStr(meta['church_name']),
      isNetwork: _toStr(meta['scope']) == 'network',
      players: _toInt(meta['players']) ?? 0,
      hidden: _toBool(meta['hidden']),
      resetsAt: resets == null ? null : DateTime.tryParse(resets)?.toLocal(),
      previousRank: _toInt(previous['rank']),
      previousPoints: _toInt(previous['points']),
      podium: rows(meta['podium']),
      around: rows(meta['around']),
    );
  }
}

class DailyChallengeHistoryPageModel extends DailyChallengeHistoryPage {
  const DailyChallengeHistoryPageModel({
    required super.days,
    required super.page,
    required super.hasMore,
  });

  factory DailyChallengeHistoryPageModel.fromJson(Map<String, dynamic> json) {
    final meta = _map(json['meta']);
    return DailyChallengeHistoryPageModel(
      days: _list(json['data']).map((d) {
        final day = _map(d);
        return DailyChallengeHistoryDay(
          date: _date(day['date']),
          questions: _list(day['questions'])
              .map((q) => DailyChallengeQuestionModel.fromJson(_map(q)))
              .toList(),
        );
      }).toList(),
      page: _toInt(meta['page']) ?? 1,
      hasMore: _toBool(meta['has_more']),
    );
  }
}
