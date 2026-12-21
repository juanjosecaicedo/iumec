import 'dart:async';
import 'package:injectable/injectable.dart';
import 'package:material_ui/material_ui.dart';
import '../di/injection.dart';
import 'push_notification_service.dart';
import '../../presentation/providers/daily_challenge_game_provider.dart';
import '../../presentation/providers/daily_challenge_provider.dart';
import '../../presentation/providers/daily_verse_provider.dart';
import '../../presentation/providers/member_session_provider.dart';

/// Keeps the daily verse and the daily challenge current without the member
/// pulling to refresh: reloads them when a push about them arrives or is
/// opened, and when the app comes back to the foreground after a while or on
/// a new day. On resume the verse is only asked again if the copy stored on
/// the device is no longer fresh (see `DailyVerseFreshness`); a push always
/// asks. Refreshes are silent, so the screens keep showing the previous
/// content until the new one arrives.
@lazySingleton
class DailyContentRefreshService {
  final PushNotificationService _pushService;

  DailyContentRefreshService(this._pushService);

  /// Coming back sooner than this on the same day does not reload anything.
  static const Duration _resumeThreshold = Duration(minutes: 2);

  final List<StreamSubscription<Map<String, dynamic>>> _subscriptions = [];
  AppLifecycleListener? _lifecycle;
  DateTime _lastRefresh = DateTime.now();

  void init() {
    dispose();
    _subscriptions
      ..add(_pushService.onMessageReceived.listen(_onPush))
      ..add(_pushService.onNotificationOpened.listen(_onPush));
    _lifecycle = AppLifecycleListener(onResume: _onResume);
  }

  void dispose() {
    for (final sub in _subscriptions) {
      sub.cancel();
    }
    _subscriptions.clear();
    _lifecycle?.dispose();
    _lifecycle = null;
  }

  void _onPush(Map<String, dynamic> data) {
    final type = data['type']?.toString() ?? '';
    if (type.startsWith('daily_verse') || data['action'] == 'open_story') {
      unawaited(refreshVerse());
    } else if (type.startsWith('daily_challenge')) {
      unawaited(refreshChallenge());
    }
  }

  void _onResume() {
    final now = DateTime.now();
    final newDay = !DateUtils.isSameDay(now, _lastRefresh);
    if (!newDay && now.difference(_lastRefresh) < _resumeThreshold) return;
    unawaited(Future.wait([refreshVerse(force: false), refreshChallenge()]));
  }

  Future<void> refreshAll() async {
    await Future.wait([refreshVerse(), refreshChallenge()]);
  }

  /// [force] skips the stored copy (a push announces a new verse).
  Future<void> refreshVerse({bool force = true}) async {
    _lastRefresh = DateTime.now();
    final member = sl<MemberSessionProvider>().profile;
    await sl<DailyVerseProvider>().loadToday(
      churchId: member?.churchId,
      memberId: member?.id,
      documentNumber: member?.documentNumber,
      forceRefresh: force,
      silent: true,
    );
  }

  /// The challenge needs an identified member; guests have nothing to load.
  Future<void> refreshChallenge() async {
    _lastRefresh = DateTime.now();
    if (sl<MemberSessionProvider>().profile == null) return;
    await Future.wait([
      sl<DailyChallengeProvider>().load(silent: true),
      sl<DailyChallengeGameProvider>().load(silent: true),
    ]);
  }
}
