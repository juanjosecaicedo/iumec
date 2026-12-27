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
  static const _openedChestKey = 'dc_chest_opened';

  final Loadable<ChallengeProgress> _progress = Loadable();
  final List<ChallengeEvent> _pending = [];

  ChallengeProgress? get progress => _progress.value;
  bool get loading => _progress.loading;
  String? get error => _progress.error;

  Future<void> load({bool silent = false}) async {
    await _readChest();
    await _progress.run(
      _getProgress,
      fallbackError: 'No pudimos cargar tu progreso.',
      notify: notifyListeners,
      silent: silent,
    );
  }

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

  static String get _day => DateTime.now().toIso8601String().substring(0, 10);

  String? _touchedOn;

  /// Whether the member already touched today's chest to open it. The points
  /// are added by the server; opening it is only part of the game.
  bool get chestTouched => _touchedOn == _day;

  Future<void> touchChest() async {
    _touchedOn = _day;
    notifyListeners();
    await _firstTime(_openedChestKey, _day);
  }

  Future<void> _readChest() async {
    try {
      _touchedOn ??= (await SharedPreferences.getInstance()).getString(_openedChestKey);
    } catch (_) {
      // Without it the chest can simply be opened again.
    }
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
