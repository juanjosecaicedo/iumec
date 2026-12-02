import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../design_system.dart';
import '../../providers/auth_provider.dart';
import '../../providers/member_session_provider.dart';
import 'home_admin_header_bar.dart';
import 'home_admin_metrics_section.dart';
import 'home_daily_sections.dart';
import 'home_featured_event_section.dart';
import 'home_featured_news_section.dart';
import 'home_footer.dart';
import 'home_hero_card.dart';
import 'home_member_welcome_card.dart';
import 'home_next_service_section.dart';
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
    final memberId = context.watch<MemberSessionProvider>().profile?.id;
    return LayoutBuilder(
      builder: (context, constraints) {
        final isTwoColumn = constraints.maxWidth >= 720;

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: LuminaFaithDesignSystem.maxContentWidth,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: horizontalMargin),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isAuthenticated)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: HomeAdminHeaderBar(
                        showMetrics: showAdminMetrics,
                        onToggleMetrics: onToggleAdminMetrics,
                      ),
                    ),
                  if (memberId != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: HomeMemberWelcomeCard(
                        onOpenAppointments: () => onNavigateToTab(3),
                      ),
                    ),
                  if (memberId != null)
                    HomeNextServiceSection(key: ValueKey(memberId), memberId: memberId),
                  const HomeDailySections(),
                  HomeHeroCard(onViewSchedules: () => onNavigateToTab(1)),
                  HomeAdminMetricsSection(showMetrics: showAdminMetrics),
                  if (isTwoColumn)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: HomeFeaturedEventSection(
                            onViewChurches: () => onNavigateToTab(1),
                          ),
                        ),
                        const SizedBox(width: LuminaFaithDesignSystem.spaceMd),
                        const Expanded(child: HomeFeaturedNewsSection()),
                      ],
                    )
                  else ...[
                    HomeFeaturedEventSection(
                      onViewChurches: () => onNavigateToTab(1),
                    ),
                    const HomeFeaturedNewsSection(),
                  ],
                  const HomeSocialChannelsCard(),
                  const SizedBox(height: 16),
                  const HomeFooter(),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
