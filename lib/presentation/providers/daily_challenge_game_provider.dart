import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/daily_challenge_groups.dart';
import '../../domain/entities/daily_challenge_progress.dart';
import '../../domain/usecases/get_daily_challenge_progress_usecase.dart';
import 'loadable.dart';
import 'safe_notifier_mixin.dart';

/// The hub's progress (streak, missions, league, cell, badges) and the queue
/// of celebrations waiting to be shown.
@lazySingleton
class DailyChallengeGameProvider extends ChangeNotifier with SafeNotifierMixin {
  final GetDailyChallengeProgressUseCase _getProgress;

  DailyChallengeGameProvider(this._getProgress);

  static const _seenLeagueKey = 'dc_league_result_seen';
  static const _seenFreezeKey = 'dc_freeze_used_seen';

  final Loadable<ChallengeProgress> _progress = Loadable();
  final List<ChallengeEvent> _pending = [];

  ChallengeProgress? get progress => _progress.value;
  bool get loading => _progress.loading;
  String? get error => _progress.error;

  Future<void> load({bool silent = false}) => _progress.run(
        _getProgress,
        fallbackError: 'No pudimos cargar tu progreso.',
        notify: notifyListeners,
        silent: silent,
      );

  /// Keeps the events of an answer to celebrate them, then refreshes the hub.
  void addEvents(List<ChallengeEvent> events) {
    _pending.addAll(events.where((e) => e.isBig));
    notifyListeners();
    load(silent: true);
  }

  /// The next celebration to show, if any, removing it from the queue.
  ChallengeEvent? takeCelebration() => _pending.isEmpty ? null : _pending.removeAt(0);

  /// Last week's league result, once per week.
  Future<bool> shouldShowLeagueResult() async {
    final previous = progress?.league.previous;
    if (previous == null) return false;
    return _firstTime(_seenLeagueKey, previous.weekStart.toIso8601String());
  }

  /// A freeze spent overnight, once per day it was used.
  Future<bool> shouldShowFreezeUsed() async {
    final usedOn = progress?.streak.lastFreezeUsedOn;
    if (usedOn == null || DateTime.now().difference(usedOn).inDays > 2) return false;
    return _firstTime(_seenFreezeKey, usedOn.toIso8601String());
  }

  Future<bool> _firstTime(String key, String value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getString(key) == value) return false;
      await prefs.setString(key, value);
      return true;
    } catch (_) {
      return false;
    }
  }
}
