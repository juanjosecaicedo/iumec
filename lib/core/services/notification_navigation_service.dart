import 'dart:async';
import 'package:injectable/injectable.dart';
import 'package:material_ui/material_ui.dart';
import '../di/injection.dart';
import 'push_notification_service.dart';
import '../../presentation/providers/member_session_provider.dart';
import '../../presentation/providers/daily_verse_assignment_provider.dart';
import '../../presentation/providers/daily_verse_provider.dart';
import '../../presentation/screens/chat/chats_shell_screen.dart';
import '../../presentation/screens/my_daily_verses/my_daily_verses_shell_screen.dart';
import '../../presentation/daily_verse/daily_verse_story_screen.dart';
import '../../presentation/screens/daily_challenge/competition/daily_challenge_competition_screen.dart';
import '../../presentation/screens/daily_challenge/daily_challenge_routes.dart';
import '../../presentation/screens/daily_challenge/daily_challenge_shell_screen.dart';
import '../../presentation/screens/daily_challenge/friends/friends_challenge_screen.dart';
import '../../presentation/screens/event_store/my_purchases_shell_screen.dart';
import '../../presentation/screens/kids/kids_shell_screen.dart';
import '../../presentation/screens/news/news_detail_screen.dart';
import '../../presentation/screens/prayer_requests_shell_screen.dart';

@lazySingleton
class NotificationNavigationService {
  final PushNotificationService _pushService;
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  StreamSubscription<Map<String, dynamic>>? _subscription;
  StreamSubscription<Map<String, dynamic>>? _received;
  bool _isNavigating = false;

  NotificationNavigationService(this._pushService);

  void init() {
    _subscription?.cancel();
    _subscription = _pushService.onNotificationOpened.listen((data) {
      handleNotification(data);
    });
    // An assignment push in the foreground updates the card right away.
    _received?.cancel();
    _received = _pushService.onMessageReceived.listen((data) {
      if (data['type'] == 'daily_verse_assignment') sl<DailyVerseAssignmentProvider>().refresh();
    });

    final initialData = _pushService.pendingNotificationData;
    if (initialData != null) {
      _pushService.clearPendingNotificationData();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        handleNotification(initialData);
      });
    }
  }

  void dispose() {
    _subscription?.cancel();
    _subscription = null;
    _received?.cancel();
    _received = null;
  }

  Future<void> handleNotification(Map<String, dynamic> data) async {
    final type = data['type']?.toString();
    final action = data['action']?.toString();

    if (type == 'daily_verse_assignment' || action == 'open_my_daily_verses') {
      await _openMyDailyVerses();
    } else if (type == 'daily_verse' ||
        type == 'daily_verse_published' ||
        action == 'open_story') {
      await _openDailyVerseStory();
    } else if (type != null && type.startsWith('daily_challenge')) {
      // Reminders, streak, freezes, league results, competitions and friend
      // challenges; a competition or friend challenge opens over the hub.
      await _openDailyChallenge(
        competitionId: int.tryParse('${data['competition_id'] ?? ''}'),
        friendChallengeId: int.tryParse('${data['friend_challenge_id'] ?? ''}'),
      );
    } else if (type == 'chat_message') {
      await _openChat(int.tryParse('${data['conversation_id'] ?? ''}'));
    } else if (type != null && type.startsWith('kids_checkin_')) {
      // A teacher's call, a pickup to review or a child handed over.
      await _push((_) => const KidsShellScreen());
    } else if (type == 'event_order') {
      // Sent, cancelled by the church, or expired without being picked up.
      await _push((_) => const MyPurchasesShellScreen());
    } else if (type != null && type.startsWith('prayer_')) {
      // Someone prayed, encouraged, an urgent request or a renewal reminder.
      await _openPrayerWall();
    } else if (type == 'news_published' || type == 'news_comment_reply') {
      final newsId = int.tryParse('${data['news_id'] ?? ''}');
      if (newsId != null) {
        await _push((_) => NewsDetailScreen.page(newsId: newsId, openComments: type == 'news_comment_reply'));
      }
    }
  }

  /// Opens [builder] once the navigator is ready, ignoring taps while one is opening.
  Future<void> _push(WidgetBuilder builder) async {
    if (_isNavigating) return;
    _isNavigating = true;
    try {
      for (var i = 0; i < 10; i++) {
        if (navigatorKey.currentState != null) break;
        await Future<void>.delayed(const Duration(milliseconds: 200));
      }
      await navigatorKey.currentState?.push<void>(MaterialPageRoute(builder: builder));
    } finally {
      _isNavigating = false;
    }
  }

  /// Prayer wall notifications open the wall.
  Future<void> _openPrayerWall() async {
    if (_isNavigating) return;
    _isNavigating = true;
    try {
      for (var i = 0; i < 10; i++) {
        if (navigatorKey.currentState != null) break;
        await Future<void>.delayed(const Duration(milliseconds: 200));
      }
      await navigatorKey.currentState?.push<void>(
        MaterialPageRoute(builder: (_) => const PrayerRequestsShellScreen()),
      );
    } finally {
      _isNavigating = false;
    }
  }

  /// A message, or having been added to a team, opens that chat over the list.
  Future<void> _openChat(int? conversationId) async {
    if (_isNavigating) return;
    _isNavigating = true;
    try {
      for (var i = 0; i < 10; i++) {
        if (navigatorKey.currentState != null) break;
        await Future<void>.delayed(const Duration(milliseconds: 200));
      }
      await navigatorKey.currentState?.push<void>(
        MaterialPageRoute(
          builder: (_) => ChatsShellScreen(conversationId: conversationId),
        ),
      );
    } finally {
      _isNavigating = false;
    }
  }

  /// Push reminders open the daily challenge hub (and the competition or
  /// friend challenge, if any).
  Future<void> _openDailyChallenge({int? competitionId, int? friendChallengeId}) async {
    if (_isNavigating) return;
    _isNavigating = true;
    try {
      for (var i = 0; i < 10; i++) {
        if (navigatorKey.currentState != null) break;
        await Future<void>.delayed(const Duration(milliseconds: 200));
      }
      final navigator = navigatorKey.currentState;
      final hub = navigator?.push<void>(
        MaterialPageRoute(builder: (_) => const DailyChallengeShellScreen()),
      );
      if (competitionId != null) {
        await navigator?.push<void>(dailyChallengeRoute(DailyChallengeCompetitionScreen(competitionId: competitionId)));
      } else if (friendChallengeId != null) {
        await navigator?.push<void>(dailyChallengeRoute(FriendsChallengeScreen(challengeId: friendChallengeId)));
      }
      await hub;
    } finally {
      _isNavigating = false;
    }
  }

  /// Assignment pushes (chosen, reminders, changes) open "Mis publicaciones",
  /// where the assignment card is, checked again first.
  Future<void> _openMyDailyVerses() async {
    if (_isNavigating) return;
    _isNavigating = true;
    try {
      for (var i = 0; i < 10; i++) {
        if (navigatorKey.currentState != null) break;
        await Future<void>.delayed(const Duration(milliseconds: 200));
      }
      final profile = sl<MemberSessionProvider>().profile;
      unawaited(sl<DailyVerseAssignmentProvider>().refresh(
        memberId: profile?.id,
        documentNumber: profile?.documentNumber,
        churchId: profile?.churchId,
      ));
      await navigatorKey.currentState?.push<void>(
        MaterialPageRoute(builder: (_) => const MyDailyVersesShellScreen()),
      );
    } finally {
      _isNavigating = false;
    }
  }

  Future<void> _openDailyVerseStory() async {
    if (_isNavigating) return;
    _isNavigating = true;

    try {
      for (var i = 0; i < 10; i++) {
        if (navigatorKey.currentContext != null) break;
        await Future<void>.delayed(const Duration(milliseconds: 200));
      }

      final memberSession = sl<MemberSessionProvider>();
      final member = memberSession.profile;
      final dailyVerseProvider = sl<DailyVerseProvider>();

      // The push announces a new verse: never reopen the one kept in memory.
      await dailyVerseProvider.loadToday(
        churchId: member?.churchId,
        memberId: member?.id,
        documentNumber: member?.documentNumber,
        forceRefresh: true,
        silent: true,
      );

      final today = dailyVerseProvider.today;
      if (today == null || !today.hasVerse) {
        debugPrint(
          '[NotificationNavigationService] No daily verse available today',
        );
        return;
      }

      final navState = navigatorKey.currentState;
      if (navState == null) {
        debugPrint(
          '[NotificationNavigationService] Navigator state unavailable',
        );
        return;
      }

      await navState.push<void>(
        MaterialPageRoute<void>(
          fullscreenDialog: true,
          builder: (_) => DailyVerseStoryScreen(
            today: today,
            memberId: member?.id,
            documentNumber: member?.documentNumber,
            churchId: member?.churchId,
          ),
        ),
      );
    } catch (e) {
      debugPrint('[NotificationNavigationService] Error opening story: $e');
    } finally {
      _isNavigating = false;
    }
  }
}
