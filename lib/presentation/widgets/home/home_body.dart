import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../design_system.dart';
import '../../providers/auth_provider.dart';
import '../../providers/member_session_provider.dart';
import 'home_admin_header_bar.dart';
import 'home_admin_metrics_section.dart';
import 'home_daily_verse_section.dart';
import 'home_featured_event_section.dart';
import 'home_featured_news_section.dart';
import 'home_footer.dart';
import 'home_hero_card.dart';
import 'home_member_welcome_card.dart';
import 'home_quick_actions_section.dart';
import 'home_social_channels_card.dart';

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
    final horizontalMargin = LuminaFaithDesignSystem.getPageMargin(context);
    final isAuthenticated = context.watch<AuthProvider>().isAuthenticated;
    final hasMember = context.watch<MemberSessionProvider>().profile != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isAuthenticated)
          Padding(
            padding: EdgeInsets.fromLTRB(
              horizontalMargin,
              12,
              horizontalMargin,
              0,
            ),
            child: HomeAdminHeaderBar(
              showMetrics: showAdminMetrics,
              onToggleMetrics: onToggleAdminMetrics,
            ),
          ),
        if (hasMember)
          Padding(
            padding: EdgeInsets.fromLTRB(
              horizontalMargin,
              12,
              horizontalMargin,
              0,
            ),
            child: HomeMemberWelcomeCard(
              onOpenAppointments: () => onNavigateToTab(3),
            ),
          ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            horizontalMargin,
            14,
            horizontalMargin,
            16,
          ),
          child: const HomeDailyVerseSection(),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontalMargin),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HomeHeroCard(onViewSchedules: () => onNavigateToTab(1)),
              HomeAdminMetricsSection(showMetrics: showAdminMetrics),
              HomeQuickActionsSection(onNavigateToTab: onNavigateToTab),
              HomeFeaturedEventSection(
                onViewChurches: () => onNavigateToTab(1),
              ),
              const HomeFeaturedNewsSection(),
              const HomeSocialChannelsCard(),
              const SizedBox(height: 16),
              const HomeFooter(),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ],
    );
  }
}
