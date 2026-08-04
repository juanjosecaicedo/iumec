import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/di/injection.dart';
import '../../design_system.dart';
import '../../presentation/providers/auth_provider.dart';
import '../../presentation/providers/member_session_provider.dart';
import '../../presentation/providers/my_appointments_provider.dart';
import '../../presentation/providers/my_attendances_provider.dart';
import '../../presentation/providers/my_volunteer_enrollments_provider.dart';
import '../../presentation/providers/registration_provider.dart';
import '../../presentation/providers/statistics_provider.dart';
import '../../presentation/providers/volunteer_opportunities_provider.dart';
import '../../presentation/providers/volunteering_config_provider.dart';
import '../screens/churches_screen.dart';
import '../screens/home_screen.dart';
import '../screens/login_screen.dart';
import '../screens/registration_screen.dart';
import 'appointments_tab_shell.dart';
import 'attendance_tab_shell.dart';
import 'bottom_nav_bar.dart';
import 'volunteering_tab_shell.dart';

const _volunteeringTabIndex = 5;

class NavigationShell extends StatefulWidget {
  const NavigationShell({super.key});

  @override
  State<NavigationShell> createState() => _NavigationShellState();
}

class _NavigationShellState extends State<NavigationShell> {
  int _currentIndex = 0;

  void _onTabChanged(int index) {
    setState(() => _currentIndex = index);
    if (index == _volunteeringTabIndex) {
      sl<VolunteeringConfigProvider>().ensureLoaded();
    }
  }

  String _initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: LuminaFaithDesignSystem.surfaceContainerLowest,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        title: Row(
          children: [
            const ClipOval(
              child: SizedBox(
                width: 30,
                height: 30,
                child: Image(
                  image: AssetImage('assets/logo.png'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'IUMEC',
              style: LuminaFaithDesignSystem.headlineSm.copyWith(
                color: LuminaFaithDesignSystem.onBackground,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        actions: [
          /*IconButton(
                icon: const Icon(Icons.notifications_none_outlined,
                    color: LuminaFaithDesignSystem.onBackground),
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('No hay nuevas notificaciones.')),
                ),
                tooltip: 'Notificaciones',
              ),*/
          if (user != null)
            PopupMenuButton<String>(
              tooltip: 'Cuenta',
              onSelected: (value) {
                if (value == 'logout') {
                  context.read<AuthProvider>().logout();
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: 'logout',
                  child: Row(
                    children: [
                      Icon(
                        Icons.logout,
                        size: 18,
                        color: LuminaFaithDesignSystem.error,
                      ),
                      SizedBox(width: 8),
                      Text('Cerrar sesión'),
                    ],
                  ),
                ),
              ],
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: LuminaFaithDesignSystem.primaryContainer,
                    child: Text(
                      _initials(user.name),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 100),
                    child: Text(
                      user.name,
                      style: LuminaFaithDesignSystem.bodySm.copyWith(
                        color: LuminaFaithDesignSystem.onBackground,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                  const Icon(
                    Icons.arrow_drop_down,
                    size: 18,
                    color: LuminaFaithDesignSystem.secondary,
                  ),
                ],
              ),
            )
          else
            IconButton(
              icon: const Icon(
                Icons.account_circle_outlined,
                color: LuminaFaithDesignSystem.onBackground,
              ),
              onPressed: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const LoginScreen())),
              tooltip: 'Iniciar sesión',
            ),
          const SizedBox(width: 8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(
            color: LuminaFaithDesignSystem.cardBorderColor,
            height: 1.0,
          ),
        ),
      ),
      body: Stack(
        children:
            [
              ChangeNotifierProvider(
                create: (_) => sl<StatisticsProvider>(),
                child: HomeScreen(onNavigateToTab: _onTabChanged),
              ),
              const ChurchesScreen(),
              ChangeNotifierProvider(
                create: (_) => sl<RegistrationProvider>(),
                child: const RegistrationScreen(),
              ),
              MultiProvider(
                providers: [
                  ChangeNotifierProvider.value(
                    value: sl<MemberSessionProvider>(),
                  ),
                  ChangeNotifierProvider.value(
                    value: sl<MyAppointmentsProvider>(),
                  ),
                ],
                child: const AppointmentsTabShell(),
              ),
              MultiProvider(
                providers: [
                  ChangeNotifierProvider.value(
                    value: sl<MemberSessionProvider>(),
                  ),
                  ChangeNotifierProvider.value(
                    value: sl<MyAttendancesProvider>(),
                  ),
                ],
                child: const AttendanceTabShell(),
              ),
              MultiProvider(
                providers: [
                  ChangeNotifierProvider.value(
                    value: sl<MemberSessionProvider>(),
                  ),
                  ChangeNotifierProvider.value(
                    value: sl<VolunteerOpportunitiesProvider>(),
                  ),
                  ChangeNotifierProvider.value(
                    value: sl<MyVolunteerEnrollmentsProvider>(),
                  ),
                ],
                child: const VolunteeringTabShell(),
              ),
            ].asMap().entries.map((entry) {
              final isActive = entry.key == _currentIndex;
              return Positioned.fill(
                child: IgnorePointer(
                  ignoring: !isActive,
                  child: AnimatedOpacity(
                    opacity: isActive ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeInOut,
                    child: entry.value,
                  ),
                ),
              );
            }).toList(),
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: _onTabChanged,
      ),
    );
  }
}
