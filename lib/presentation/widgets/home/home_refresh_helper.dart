import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import '../../../core/di/injection.dart';
import '../../providers/auth_provider.dart';
import '../../providers/churches_provider.dart';
import '../../providers/daily_challenge_provider.dart';
import '../../providers/daily_verse_provider.dart';
import '../../providers/events_provider.dart';
import '../../providers/home_community_provider.dart';
import '../../providers/member_session_provider.dart';
import '../../providers/my_appointments_provider.dart';
import '../../providers/news_engagement_provider.dart';
import '../../providers/news_provider.dart';
import '../../providers/statistics_provider.dart';
import '../../providers/worship_next_service_provider.dart';

Future<void> loadHomeData(BuildContext context, {bool refresh = false}) async {
  final churchesProvider = context.read<ChurchesProvider>();
  final eventsProvider = context.read<EventsProvider>();
  final dailyVerseProvider = context.read<DailyVerseProvider>();
  final newsProvider = context.read<NewsProvider>();
  final member = context.read<MemberSessionProvider>().profile;
  final isAuthenticated = context.read<AuthProvider>().isAuthenticated;
  final statsProvider = context.read<StatisticsProvider>();
  final appointments = sl<MyAppointmentsProvider>();

  Future<void> loadNews() async {
    // The home shows every news, whatever was last searched in the feed.
    if (newsProvider.isFiltered) newsProvider.reset();
    await newsProvider.loadFirst(memberId: member?.id, documentNumber: member?.documentNumber);
    sl<NewsEngagementProvider>().syncAll(newsProvider.items);
  }

  final futures = <Future>[
    churchesProvider.loadChurches(),
    eventsProvider.loadEvents(forceRefresh: refresh),
    dailyVerseProvider.loadToday(
      churchId: member?.churchId,
      memberId: member?.id,
      documentNumber: member?.documentNumber,
      forceRefresh: refresh,
    ),
    loadNews(),
    if (member != null)
      refresh
          ? appointments.refresh(member.id)
          : appointments.loadFirst(member.id),
    if (refresh && isAuthenticated) statsProvider.load(),
    if (member != null) sl<DailyChallengeProvider>().load(),
    if (member != null && refresh) sl<HomeCommunityProvider>().load(member.id),
    if (member != null) sl<WorshipNextServiceProvider>().load(force: refresh),
  ];

  await Future.wait(futures);
}
