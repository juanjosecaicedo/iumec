import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/di/injection.dart';
import '../providers/churches_provider.dart';
import '../providers/events_provider.dart';
import '../providers/member_session_provider.dart';
import '../providers/my_appointments_provider.dart';
import '../providers/my_attendances_provider.dart';
import '../providers/my_volunteer_enrollments_provider.dart';
import '../providers/news_provider.dart';
import '../providers/registration_provider.dart';
import '../providers/statistics_provider.dart';
import '../providers/volunteer_opportunities_provider.dart';
import '../screens/churches_screen.dart';
import '../screens/home_screen.dart';
import '../screens/registration_screen.dart';
import 'appointments_tab_shell.dart';
import 'attendance_tab_shell.dart';
import 'volunteering_tab_shell.dart';

/// Builds the indexed tab pages for [NavigationShell].
List<Widget> buildNavigationTabs({
  required bool isAuthenticated,
  required ValueChanged<int> onTabChanged,
}) {
  return [
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) {
            final p = sl<StatisticsProvider>();
            if (isAuthenticated) p.load();
            return p;
          },
        ),
        ChangeNotifierProvider(create: (_) => sl<EventsProvider>()..loadEvents()),
        ChangeNotifierProvider.value(value: sl<ChurchesProvider>()..loadChurches()),
        ChangeNotifierProvider.value(value: sl<NewsProvider>()),
      ],
      child: HomeScreen(onNavigateToTab: onTabChanged),
    ),
    const ChurchesScreen(),
    ChangeNotifierProvider(create: (_) => sl<RegistrationProvider>(), child: const RegistrationScreen()),
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: sl<MemberSessionProvider>()),
        ChangeNotifierProvider.value(value: sl<MyAppointmentsProvider>()),
      ],
      child: const AppointmentsTabShell(),
    ),
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: sl<MemberSessionProvider>()),
        ChangeNotifierProvider.value(value: sl<MyAttendancesProvider>()),
      ],
      child: const AttendanceTabShell(),
    ),
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: sl<MemberSessionProvider>()),
        ChangeNotifierProvider.value(value: sl<VolunteerOpportunitiesProvider>()),
        ChangeNotifierProvider.value(value: sl<MyVolunteerEnrollmentsProvider>()),
      ],
      child: const VolunteeringTabShell(),
    ),
  ];
}
