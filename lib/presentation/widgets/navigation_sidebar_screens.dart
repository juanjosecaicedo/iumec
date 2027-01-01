import 'package:material_ui/material_ui.dart';
import '../screens/app_settings_screen.dart';
import '../screens/chat/chats_shell_screen.dart';
import '../screens/courses_shell_screen.dart';
import '../screens/daily_challenge/daily_challenge_shell_screen.dart';
import '../screens/digital_card_shell_screen.dart';
import '../screens/event_store/my_purchases_shell_screen.dart';
import '../screens/events/event_list_screen.dart';
import '../screens/kids/kids_shell_screen.dart';
import '../screens/member_community_shell_screen.dart';
import '../screens/member_settings_shell_screen.dart';
import '../screens/my_daily_verses/my_daily_verses_shell_screen.dart';
import '../screens/offerings_shell_screen.dart';
import '../screens/pastoral_visits_shell_screen.dart';
import '../screens/prayer_requests_shell_screen.dart';
import '../screens/reading_plans_shell_screen.dart';
import '../screens/sermons_shell_screen.dart';
import '../screens/small_groups_shell_screen.dart';
import '../screens/testimonies_shell_screen.dart';
import '../screens/worship/worship_shell_screen.dart';
import 'navigation_tab_indices.dart';

/// Builds the active top-level sidebar destination hosted inside [NavigationShell].
/// Returns `null` when [index] belongs to one of the core indexed tabs (`0..5`).
Widget? buildSidebarDestination(int index) {
  return switch (index) {
    NavigationTabIndex.events => const EventListScreen(),
    NavigationTabIndex.prayer => const PrayerRequestsShellScreen(),
    NavigationTabIndex.community => const MemberCommunityShellScreen(),
    NavigationTabIndex.courses => const CoursesShellScreen(),
    NavigationTabIndex.digitalCard => const DigitalCardShellScreen(),
    NavigationTabIndex.offerings => const OfferingsShellScreen(),
    NavigationTabIndex.smallGroups => const SmallGroupsShellScreen(),
    NavigationTabIndex.worship => const WorshipShellScreen(),
    NavigationTabIndex.profile => const MemberSettingsShellScreen(),
    NavigationTabIndex.reading => const ReadingPlansShellScreen(),
    NavigationTabIndex.dailyChallenge => const DailyChallengeShellScreen(),
    NavigationTabIndex.sermons => const SermonsShellScreen(),
    NavigationTabIndex.visits => const PastoralVisitsShellScreen(),
    NavigationTabIndex.testimonies => const TestimoniesShellScreen(),
    NavigationTabIndex.myDailyVerses => const MyDailyVersesShellScreen(),
    NavigationTabIndex.chats => const ChatsShellScreen(),
    NavigationTabIndex.kids => const KidsShellScreen(),
    NavigationTabIndex.purchases => const MyPurchasesShellScreen(),
    NavigationTabIndex.settings => const AppSettingsScreen(),
    _ => null,
  };
}

/// Renders the persistent core tabs and mounts the active sidebar destination on demand.
class NavigationTabStack extends StatelessWidget {
  final List<Widget> coreTabs;
  final int currentIndex;

  const NavigationTabStack({
    super.key,
    required this.coreTabs,
    required this.currentIndex,
  });

  @override
  Widget build(BuildContext context) {
    final sidebarDestination = buildSidebarDestination(currentIndex);
    return Stack(
      children: [
        for (final entry in coreTabs.asMap().entries)
          Positioned.fill(
            child: IgnorePointer(
              ignoring: entry.key != currentIndex,
              child: AnimatedOpacity(
                opacity: entry.key == currentIndex ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeInOut,
                child: clearOfNavBar(entry.key, entry.value),
              ),
            ),
          ),
        if (sidebarDestination != null)
          Positioned.fill(
            child: KeyedSubtree(
              key: ValueKey<int>(currentIndex),
              child: clearOfNavBar(currentIndex, sidebarDestination),
            ),
          ),
      ],
    );
  }
}

/// The floating bottom bar sits over the screens (`extendBody`). Inicio
/// scrolls behind it, so the bar's glass shows; it adds the room at the end
/// itself. The other screens stop above the bar so nothing is hidden.
Widget clearOfNavBar(int index, Widget child) => index == NavigationTabIndex.home
    ? child
    : SafeArea(top: false, left: false, right: false, child: child);
