import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/di/injection.dart';
import '../../core/l10n/app_strings.dart';
import '../../design_system.dart';
import '../../presentation/providers/auth_provider.dart';
import '../../presentation/providers/churches_provider.dart';
import '../../presentation/providers/events_provider.dart';
import '../../presentation/providers/member_session_provider.dart';
import '../../presentation/providers/my_appointments_provider.dart';
import '../../presentation/providers/my_attendances_provider.dart';
import '../../presentation/providers/my_volunteer_enrollments_provider.dart';
import '../../presentation/providers/news_provider.dart';
import '../../presentation/providers/registration_provider.dart';
import '../../presentation/providers/statistics_provider.dart';
import '../../presentation/providers/volunteer_opportunities_provider.dart';
import '../../presentation/providers/volunteering_config_provider.dart';
import '../screens/app_settings_screen.dart';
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
    final memberSession = context.watch<MemberSessionProvider>();
    final member = memberSession.profile;
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.colorScheme.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: 0,
        leading: IconButton(
          icon: Icon(
            Icons.settings_outlined,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          tooltip: strings.settingsTitle,
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AppSettingsScreen()),
            );
          },
        ),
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
              style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        actions: [
          if (user != null)
            PopupMenuButton<String>(
              tooltip: context.tr('Cuenta Administrador'),
              onSelected: (value) {
                if (value == 'logout') {
                  context.read<AuthProvider>().logout();
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  enabled: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.name,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      Text(
                        context.tr('Administrador / Pastor'),
                        style: TextStyle(
                          fontSize: 11,
                          color: LuminaFaithDesignSystem.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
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
                      Text(context.tr('Cerrar sesión')),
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
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                  Icon(
                    Icons.arrow_drop_down,
                    size: 18,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
            )
          else if (member != null)
            PopupMenuButton<String>(
              tooltip: context.tr('Sesión de Miembro'),
              onSelected: (value) {
                if (value == 'clear_member') {
                  context.read<MemberSessionProvider>().clearSession();
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  enabled: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        member.fullName,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      Text(
                        'Doc: ${member.documentNumber}',
                        style: TextStyle(
                          fontSize: 11,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                PopupMenuItem(
                  value: 'clear_member',
                  child: Row(
                    children: [
                      Icon(
                        Icons.exit_to_app,
                        size: 18,
                        color: LuminaFaithDesignSystem.error,
                      ),
                      SizedBox(width: 8),
                      Text(context.tr('Cambiar documento')),
                    ],
                  ),
                ),
              ],
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: LuminaFaithDesignSystem.primaryContainer.withValues(
                    alpha: 0.12,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: LuminaFaithDesignSystem.primaryContainer.withValues(
                      alpha: 0.3,
                    ),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 12,
                      backgroundColor: LuminaFaithDesignSystem.primary,
                      child: Text(
                        _initials(member.fullName),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 80),
                      child: Text(
                        member.firstName,
                        style: Theme.of(context).textTheme.bodySmall!.copyWith(
                          color: LuminaFaithDesignSystem.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                    const Icon(
                      Icons.arrow_drop_down,
                      size: 16,
                      color: LuminaFaithDesignSystem.primary,
                    ),
                  ],
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: InkWell(
                onTap: () => Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => const LoginScreen())),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: theme.colorScheme.outlineVariant),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.person_outline,
                        size: 15,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        strings.signIn,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(width: 8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(
            color: Theme.of(context).colorScheme.outlineVariant,
            height: 1.0,
          ),
        ),
      ),
      body: Stack(
        children:
            [
              MultiProvider(
                providers: [
                  ChangeNotifierProvider(
                    create: (_) {
                      final p = sl<StatisticsProvider>();
                      if (auth.isAuthenticated) {
                        p.load();
                      }
                      return p;
                    },
                  ),
                  ChangeNotifierProvider(
                    create: (_) => sl<EventsProvider>()..loadEvents(),
                  ),
                  ChangeNotifierProvider.value(
                    value: sl<ChurchesProvider>()..loadChurches(),
                  ),
                  ChangeNotifierProvider.value(value: sl<NewsProvider>()),
                ],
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
