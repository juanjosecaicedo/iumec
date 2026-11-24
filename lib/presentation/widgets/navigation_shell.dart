import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/di/injection.dart';
import '../../presentation/providers/auth_provider.dart';
import '../../presentation/providers/churches_provider.dart';
import '../../presentation/providers/volunteering_config_provider.dart';
import 'bottom_nav_bar.dart';
import 'navigation_app_bar.dart';
import 'navigation_tabs.dart';
import 'registration/open_registration_onboarding.dart';
import 'sidebar/app_sidebar.dart';

const _registrationTabIndex = 2;
const _volunteeringTabIndex = 5;

class NavigationShell extends StatefulWidget {
  const NavigationShell({super.key});

  @override
  State<NavigationShell> createState() => _NavigationShellState();
}

class _NavigationShellState extends State<NavigationShell> {
  int _currentIndex = 0;
  bool _isSidebarOpen = false;
  final FocusNode _menuButtonFocusNode = FocusNode();

  @override
  void dispose() {
    _menuButtonFocusNode.dispose();
    super.dispose();
  }

  void _onTabChanged(int index) {
    // Registration opens as a full-screen onboarding instead of a tab.
    if (index == _registrationTabIndex) {
      openRegistrationOnboarding(context);
      return;
    }
    setState(() => _currentIndex = index);
    if (index == _volunteeringTabIndex) {
      sl<VolunteeringConfigProvider>().ensureLoaded();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAuthenticated = context.watch<AuthProvider>().isAuthenticated;
    final tabs = buildNavigationTabs(
      isAuthenticated: isAuthenticated,
      onTabChanged: _onTabChanged,
    );

    return Stack(
      children: [
        Scaffold(
          appBar: NavigationAppBar(
            menuFocusNode: _menuButtonFocusNode,
            onOpenMenu: () => setState(() => _isSidebarOpen = true),
          ),
          body: Stack(
            children: tabs.asMap().entries.map((entry) {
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
          bottomNavigationBar: BottomNavBar(currentIndex: _currentIndex, onTap: _onTabChanged),
        ),
        ChangeNotifierProvider.value(
          value: sl<ChurchesProvider>(),
          child: AppSidebar(
            isOpen: _isSidebarOpen,
            currentTabIndex: _currentIndex,
            returnFocusNode: _menuButtonFocusNode,
            onClose: () => setState(() => _isSidebarOpen = false),
            onNavigateToTab: _onTabChanged,
          ),
        ),
      ],
    );
  }
}
