import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/di/injection.dart';
import '../../design_system.dart';
import '../../presentation/providers/appointment_session_provider.dart';
import '../../presentation/providers/my_appointments_provider.dart';
import '../../presentation/providers/registration_provider.dart';
import '../screens/churches_screen.dart';
import '../screens/home_screen.dart';
import '../screens/registration_screen.dart';
import 'appointments_tab_shell.dart';
import 'bottom_nav_bar.dart';

class NavigationShell extends StatefulWidget {
  const NavigationShell({super.key});

  @override
  State<NavigationShell> createState() => _NavigationShellState();
}

class _NavigationShellState extends State<NavigationShell> {
  int _currentIndex = 0;

  void _onTabChanged(int index) => setState(() => _currentIndex = index);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
          appBar: AppBar(
            backgroundColor: LuminaFaithDesignSystem.surfaceContainerLowest,
            elevation: 0,
            scrolledUnderElevation: 0,
            centerTitle: false,
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: LuminaFaithDesignSystem.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.church,
                    color: Colors.white,
                    size: 18,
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
              IconButton(
                icon: const Icon(
                  Icons.search,
                  color: LuminaFaithDesignSystem.onBackground,
                ),
                onPressed: () => _onTabChanged(1),
                tooltip: 'Buscar',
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
          body: IndexedStack(
            index: _currentIndex,
            children: [
              HomeScreen(onNavigateToTab: _onTabChanged),
              const ChurchesScreen(),
              ChangeNotifierProvider(
                create: (_) => sl<RegistrationProvider>(),
                child: const RegistrationScreen(),
              ),
              MultiProvider(
                providers: [
                  ChangeNotifierProvider.value(
                    value: sl<AppointmentSessionProvider>(),
                  ),
                  ChangeNotifierProvider.value(
                    value: sl<MyAppointmentsProvider>(),
                  ),
                ],
                child: const AppointmentsTabShell(),
              ),
            ],
          ),
          bottomNavigationBar: BottomNavBar(
            currentIndex: _currentIndex,
            onTap: _onTabChanged,
          ),
        );
  }
}
