import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import '../../screens/courses_shell_screen.dart';
import '../../screens/daily_challenge/daily_challenge_shell_screen.dart';
import '../../screens/digital_card_shell_screen.dart';
import '../../screens/events/event_list_screen.dart';
import '../../screens/member_community_shell_screen.dart';
import '../../screens/member_settings_shell_screen.dart';
import '../../screens/my_daily_verses/my_daily_verses_shell_screen.dart';
import '../../screens/offerings_shell_screen.dart';
import '../../screens/pastoral_visits_shell_screen.dart';
import '../../screens/prayer_requests_shell_screen.dart';
import '../../screens/reading_plans_shell_screen.dart';
import '../../screens/sermons_shell_screen.dart';
import '../../screens/small_groups_shell_screen.dart';
import '../../screens/testimonies_shell_screen.dart';
import '../../screens/worship/worship_shell_screen.dart';
import '../../../design_system.dart';
import 'app_sidebar_item_config.dart';

/// Builds the 17 quick-action items for [AppSidebar], preserving existing
/// routes, colors, icons, and the volunteering feature flag.
List<AppSidebarItemConfig> buildQuickActionSidebarItems({
  required bool volunteeringEnabled,
}) {
  return [
    const AppSidebarItemConfig(
      id: 'churches',
      labelKey: 'Sedes',
      icon: Icons.home_work_outlined,
      color: LuminaFaithDesignSystem.textPrimary,
      tabIndex: 1,
    ),
    AppSidebarItemConfig(
      id: 'events',
      labelKey: 'Eventos',
      icon: Icons.calendar_month_outlined,
      color: LuminaFaithDesignSystem.textPrimary,
      screenBuilder: (_) => const EventListScreen(),
    ),
    const AppSidebarItemConfig(
      id: 'appointments',
      labelKey: 'Citas',
      icon: Icons.access_time_outlined,
      color: LuminaFaithDesignSystem.textPrimary,
      tabIndex: 3,
    ),
    AppSidebarItemConfig(
      id: volunteeringEnabled ? 'serve' : 'register',
      labelKey: volunteeringEnabled ? 'Servir' : 'Registro',
      icon: volunteeringEnabled
          ? LucideIcons.heartHandshake
          : Icons.person_add_alt_outlined,
      color: LuminaFaithDesignSystem.textPrimary,
      tabIndex: volunteeringEnabled ? 5 : 2,
    ),
    AppSidebarItemConfig(
      id: 'prayer',
      labelKey: 'Oración',
      icon: Icons.volunteer_activism_outlined,
      color: LuminaFaithDesignSystem.textPrimary,
      screenBuilder: (_) => const PrayerRequestsShellScreen(),
    ),
    AppSidebarItemConfig(
      id: 'community',
      labelKey: 'Comunidad',
      icon: Icons.auto_awesome_outlined,
      color: LuminaFaithDesignSystem.textPrimary,
      screenBuilder: (_) => const MemberCommunityShellScreen(),
    ),
    AppSidebarItemConfig(
      id: 'courses',
      labelKey: 'Cursos',
      icon: Icons.school_outlined,
      color: LuminaFaithDesignSystem.textPrimary,
      screenBuilder: (_) => const CoursesShellScreen(),
    ),
    AppSidebarItemConfig(
      id: 'digital_card',
      labelKey: 'Carnet',
      icon: Icons.qr_code_2_outlined,
      color: LuminaFaithDesignSystem.textPrimary,
      screenBuilder: (_) => const DigitalCardShellScreen(),
    ),
    AppSidebarItemConfig(
      id: 'offerings',
      labelKey: 'Ofrendas',
      icon: Icons.volunteer_activism,
      color: LuminaFaithDesignSystem.textPrimary,
      screenBuilder: (_) => const OfferingsShellScreen(),
    ),
    AppSidebarItemConfig(
      id: 'small_groups',
      labelKey: 'Células',
      icon: Icons.groups_2_outlined,
      color: LuminaFaithDesignSystem.textPrimary,
      screenBuilder: (_) => const SmallGroupsShellScreen(),
    ),
    AppSidebarItemConfig(
      id: 'worship',
      labelKey: 'Alabanza',
      icon: LucideIcons.music,
      color: LuminaFaithDesignSystem.textPrimary,
      screenBuilder: (_) => const WorshipShellScreen(),
    ),
    AppSidebarItemConfig(
      id: 'profile',
      labelKey: 'Mi Perfil',
      icon: Icons.manage_accounts_outlined,
      color: LuminaFaithDesignSystem.textPrimary,
      screenBuilder: (_) => const MemberSettingsShellScreen(),
    ),
    AppSidebarItemConfig(
      id: 'reading',
      labelKey: 'Lectura',
      icon: Icons.menu_book_outlined,
      color: LuminaFaithDesignSystem.textPrimary,
      screenBuilder: (_) => const ReadingPlansShellScreen(),
    ),
    AppSidebarItemConfig(
      id: 'daily_challenge',
      labelKey: 'Reto diario',
      icon: Icons.emoji_events_outlined,
      color: LuminaFaithDesignSystem.textPrimary,
      screenBuilder: (_) => const DailyChallengeShellScreen(),
    ),
    AppSidebarItemConfig(
      id: 'sermons',
      labelKey: 'Prédicas',
      icon: Icons.mic_none_outlined,
      color: LuminaFaithDesignSystem.textPrimary,
      screenBuilder: (_) => const SermonsShellScreen(),
    ),
    AppSidebarItemConfig(
      id: 'visits',
      labelKey: 'Visitas',
      icon: Icons.home_outlined,
      color: LuminaFaithDesignSystem.textPrimary,
      screenBuilder: (_) => const PastoralVisitsShellScreen(),
    ),
    AppSidebarItemConfig(
      id: 'testimonies',
      labelKey: 'Testimonios',
      icon: Icons.favorite_border,
      color: LuminaFaithDesignSystem.textPrimary,
      screenBuilder: (_) => const TestimoniesShellScreen(),
    ),
    AppSidebarItemConfig(
      id: 'my_daily_verses',
      labelKey: 'Mis versículos',
      icon: LucideIcons.bookOpen,
      color: LuminaFaithDesignSystem.textPrimary,
      screenBuilder: (_) => const MyDailyVersesShellScreen(),
    ),
  ];
}
