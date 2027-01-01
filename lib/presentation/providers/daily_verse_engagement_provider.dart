import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/chat_realtime.dart';
import '../../domain/entities/daily_verse_engagement.dart';
import '../../domain/entities/daily_verse_live_event.dart';
import '../../domain/usecases/set_daily_verse_reaction_usecase.dart';
import '../../domain/usecases/get_daily_verse_engagement_usecase.dart';
import '../../domain/usecases/watch_daily_verse_usecase.dart';
import 'safe_notifier_mixin.dart';

/// Reactions state for the daily verse story currently open.
@injectable
class DailyVerseEngagementProvider extends ChangeNotifier with SafeNotifierMixin {
  final SetDailyVerseReactionUseCase _setReaction;
  final GetDailyVerseEngagementUseCase _getSummary;
  final WatchDailyVerseUseCase _watch;

  DailyVerseEngagementProvider(this._setReaction, this._getSummary, this._watch);

  late int _verseId;
  DailyVerseViewer _viewer = const DailyVerseViewer();
  DailyVerseEngagementConfig _config = const DailyVerseEngagementConfig();
  DailyVerseEngagementSummary _summary = const DailyVerseEngagementSummary();
  bool _busy = false;
  StreamSubscription<DailyVerseLiveEvent>? _live;

  /// Totals heard while the viewer's own reaction was on its way.
  DailyVerseEngagementSummary? _heard;

  int get verseId => _verseId;
  DailyVerseViewer get viewer => _viewer;
  DailyVerseEngagementConfig get config => _config;
  DailyVerseEngagementSummary get summary => _summary;
  bool get canReact => _config.canReact(identified: _viewer.isMember);
  bool get canComment => _config.canComment(identified: _viewer.isMember);

  void init({
    required int verseId,
    required DailyVerseViewer viewer,
    required DailyVerseEngagementConfig config,
    DailyVerseEngagementSummary? initial,
    ChatRealtimeConfig? realtime,
    bool refreshNow = true,
  }) {
    _verseId = verseId;
    _viewer = viewer;
    _config = config;
    if (initial != null) _summary = initial;
    if (refreshNow) refresh();
    _live?.cancel();
    _live = _watch(realtime).listen(_onLive);
  }

  void _onLive(DailyVerseLiveEvent event) {
    switch (event) {
      case DailyVerseLiveConnected():
        refresh();
      case DailyVerseTotalsChanged(:final verseId, :final totals) when verseId == _verseId:
        if (_busy) {
          _heard = totals;
        } else {
          _summary = _summary.withTotals(totals);
          notifyListeners();
        }
      case DailyVerseTotalsChanged():
        break;
    }
  }

  @override
  void dispose() {
    _live?.cancel();
    super.dispose();
  }

  Future<void> refresh() async {
    try {
      final summary = await _getSummary(_verseId, _viewer);
      // The answer to the viewer's own reaction is newer.
      if (_busy) return;
      _summary = summary;
      notifyListeners();
    } catch (_) {
      // Counts are decorative: keep the last known values on failure.
    }
  }

  /// Switches to an identified member (e.g. after the document lookup).
  void updateViewer(DailyVerseViewer viewer) {
    _viewer = viewer;
    notifyListeners();
    refresh();
  }

  /// Toggles [type]: picking the current reaction again removes it.
  /// Returns an error message to show, or null on success.
  Future<String?> react(String type) async {
    if (_busy) return null;
    final next = _summary.myReaction == type ? null : type;
    final previous = _summary;
    _summary = _optimistic(next);
    _busy = true;
    _heard = null;
    notifyListeners();
    try {
      _summary = await _setReaction(_verseId, _viewer, next);
      return null;
    } on Failure catch (f) {
      _summary = previous;
      return f.message;
    } finally {
      _busy = false;
      notifyListeners();
      // Someone else did something meanwhile and there is no telling which
      // totals are newer: ask.
      final heard = _heard;
      if (heard != null && !heard.sameTotals(_summary)) await refresh();
    }
  }

  /// The viewer shared the verse, which now has [count] shares.
  void setShares(int count) {
    _summary = _summary.copyWith(sharesCount: count);
    notifyListeners();
  }

  DailyVerseEngagementSummary _optimistic(String? next) {
    final counts = Map<String, int>.from(_summary.reactions);
    final mine = _summary.myReaction;
    if (mine != null) counts[mine] = (counts[mine] ?? 1) - 1;
    if (next != null) counts[next] = (counts[next] ?? 0) + 1;
    final total = counts.values.fold<int>(0, (a, b) => a + b);
    return DailyVerseEngagementSummary(
      reactions: counts,
      reactionsTotal: total,
      commentsCount: _summary.commentsCount,
      sharesCount: _summary.sharesCount,
      myReaction: next,
    );
  }
}
