import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/member_session_provider.dart';
import '../navigation_tab_indices.dart';
import 'home_admin_header_bar.dart';
import 'home_admin_metrics_section.dart';
import 'home_agenda_section.dart';
import 'home_assignment_section.dart';
import 'home_community_section.dart';
import 'home_daily_verse_section.dart';
import 'home_footer.dart';
import 'home_games_section.dart';
import 'home_layout.dart';
import 'home_member_or_guest_card.dart';
import 'home_news_section.dart';
import 'home_next_service_section.dart';

class HomeBody extends StatelessWidget {
  final ValueChanged<int> onNavigateToTab;
  final bool showAdminMetrics;
  final VoidCallback onToggleAdminMetrics;

  const HomeBody({
    super.key,
    required this.onNavigateToTab,
    required this.showAdminMetrics,
    required this.onToggleAdminMetrics,
  });

  @override
  Widget build(BuildContext context) {
    final isAuthenticated = context.watch<AuthProvider>().isAuthenticated;
    final memberId = context.watch<MemberSessionProvider>().profile?.id;
    return HomeLayout(
      top: isAuthenticated
          ? Padding(
              padding: const EdgeInsets.only(top: 12),
              child: HomeAdminHeaderBar(
                showMetrics: showAdminMetrics,
                onToggleMetrics: onToggleAdminMetrics,
              ),
            )
          : const SizedBox.shrink(),
      before: [
        HomeMemberOrGuestCard(
          onOpenAppointments: () => onNavigateToTab(3),
          onOpenCommunity: () => onNavigateToTab(NavigationTabIndex.community),
        ),
        if (memberId != null) HomeNextServiceSection(key: ValueKey(memberId), memberId: memberId),
        const HomeAssignmentSection(),
      ],
      verse: const HomeDailyVerseSection(),
      after: [
        const HomeGamesSection(),
        HomeAgendaSection(onViewSchedules: () => onNavigateToTab(1)),
      ],
      admin: HomeAdminMetricsSection(showMetrics: showAdminMetrics),
      community: const HomeCommunitySection(),
      news: const HomeNewsSection(),
      footer: const HomeFooter(),
    );
  }
}
