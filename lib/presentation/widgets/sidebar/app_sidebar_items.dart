import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../navigation_tab_indices.dart';
import 'app_sidebar_item_config.dart';

AppSidebarItemConfig _item(String id, String labelKey, IconData icon, int tabIndex) =>
    AppSidebarItemConfig(
      id: id,
      labelKey: labelKey,
      icon: icon,
      color: LuminaFaithDesignSystem.textPrimary,
      tabIndex: tabIndex,
    );

/// Builds the quick-action items for [AppSidebar], each mapped to its
/// top-level destination inside [NavigationShell].
List<AppSidebarItemConfig> buildQuickActionSidebarItems({
  required bool volunteeringEnabled,
}) {
  return [
    _item('churches', 'Sedes', Icons.home_work_outlined, NavigationTabIndex.churches),
    _item('events', 'Eventos', Icons.calendar_month_outlined, NavigationTabIndex.events),
    _item('purchases', 'Mis apartados', Icons.shopping_bag_outlined, NavigationTabIndex.purchases),
    _item('appointments', 'Citas', Icons.access_time_outlined, NavigationTabIndex.appointments),
    _item('attendance', 'Asistencia', Icons.event_available_outlined, NavigationTabIndex.attendance),
    _item(
      volunteeringEnabled ? 'serve' : 'register',
      volunteeringEnabled ? 'Servir' : 'Registro',
      volunteeringEnabled ? LucideIcons.heartHandshake : Icons.person_add_alt_outlined,
      volunteeringEnabled ? NavigationTabIndex.volunteering : NavigationTabIndex.registration,
    ),
    _item('prayer', 'Oración', Icons.volunteer_activism_outlined, NavigationTabIndex.prayer),
    _item('kids', 'Mis niños', Icons.child_care_outlined, NavigationTabIndex.kids),
    _item('community', 'Comunidad', Icons.auto_awesome_outlined, NavigationTabIndex.community),
    _item('courses', 'Cursos', Icons.school_outlined, NavigationTabIndex.courses),
    _item('digital_card', 'Carnet', Icons.qr_code_2_outlined, NavigationTabIndex.digitalCard),
    _item('offerings', 'Ofrendas', Icons.volunteer_activism, NavigationTabIndex.offerings),
    _item('small_groups', 'Células', Icons.groups_2_outlined, NavigationTabIndex.smallGroups),
    _item('chats', 'Chats', Icons.forum_outlined, NavigationTabIndex.chats),
    _item('worship', 'Alabanza', LucideIcons.music, NavigationTabIndex.worship),
    _item('profile', 'Mi Perfil', Icons.manage_accounts_outlined, NavigationTabIndex.profile),
    _item('reading', 'Lectura', Icons.menu_book_outlined, NavigationTabIndex.reading),
    _item('daily_challenge', 'Reto diario', Icons.emoji_events_outlined, NavigationTabIndex.dailyChallenge),
    _item('sermons', 'Prédicas', Icons.mic_none_outlined, NavigationTabIndex.sermons),
    _item('visits', 'Visitas', Icons.home_outlined, NavigationTabIndex.visits),
    _item('testimonies', 'Testimonios', Icons.favorite_border, NavigationTabIndex.testimonies),
    _item('my_daily_verses', 'Mis versículos', LucideIcons.bookOpen, NavigationTabIndex.myDailyVerses),
  ];
}
