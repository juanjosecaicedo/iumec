import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/di/injection.dart';
import '../../design_system.dart';
import '../../presentation/providers/auth_provider.dart';
import '../../presentation/providers/churches_provider.dart';
import '../../presentation/providers/volunteering_config_provider.dart';
import 'adaptive_navigation_rail.dart';
import 'bottom_nav_bar.dart';
import 'navigation_app_bar.dart';
import 'navigation_sidebar_screens.dart';
import 'navigation_tab_indices.dart';
import 'navigation_tabs.dart';
import 'registration/open_registration_onboarding.dart';
import 'sidebar/app_docked_sidebar.dart';
import 'sidebar/app_sidebar.dart';

class NavigationShell extends StatefulWidget {
  const NavigationShell({super.key});
  @override
  State<NavigationShell> createState() => _NavigationShellState();
}

class _NavigationShellState extends State<NavigationShell> {
  int _currentIndex = NavigationTabIndex.home;
  bool _isSidebarOpen = false;
  final FocusNode _menuButtonFocusNode = FocusNode();

  @override
  void dispose() {
    _menuButtonFocusNode.dispose();
    super.dispose();
  }

  void _onTabChanged(int index) {
    if (index == NavigationTabIndex.registration) {
      openRegistrationOnboarding(context);
      return;
    }
    setState(() => _currentIndex = index);
    if (index == NavigationTabIndex.volunteering) {
      sl<VolunteeringConfigProvider>().ensureLoaded();
    }
  }

  bool get _canPopApp =>
      !_isSidebarOpen && _currentIndex == NavigationTabIndex.home;

  void _onPopInvoked(bool didPop, Object? _) {
    if (didPop) return;
    if (_isSidebarOpen) {
      setState(() => _isSidebarOpen = false);
      return;
    }
    if (_currentIndex != NavigationTabIndex.home) {
      setState(() => _currentIndex = NavigationTabIndex.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAuthenticated = context.watch<AuthProvider>().isAuthenticated;
    final tabs = buildNavigationTabs(isAuthenticated: isAuthenticated, onTabChanged: _onTabChanged);
    return PopScope(
      canPop: _canPopApp,
      onPopInvokedWithResult: _onPopInvoked,
      child: NavigationShellScope(
        onNavigateToTab: _onTabChanged,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final isExpanded = width >= LuminaFaithDesignSystem.expandedBreakpoint;
            final isMedium = !isExpanded && width >= LuminaFaithDesignSystem.compactBreakpoint;
            return ChangeNotifierProvider.value(
              value: sl<ChurchesProvider>(),
              child: Stack(
                children: [
                  Scaffold(
                    // The floating bar sits over the screen, which scrolls behind it.
                    extendBody: true,
                    appBar: NavigationAppBar(menuFocusNode: _menuButtonFocusNode, showMenuButton: !isExpanded, onOpenMenu: () => setState(() => _isSidebarOpen = true)),
                    body: Row(
                      children: [
                        if (isExpanded) AppDockedSidebar(currentTabIndex: _currentIndex, onNavigateToTab: _onTabChanged),
                        if (isMedium) AdaptiveNavigationRail(currentIndex: _currentIndex, onTap: _onTabChanged),
                        Expanded(child: NavigationTabStack(coreTabs: tabs, currentIndex: _currentIndex)),
                      ],
                    ),
                    bottomNavigationBar: (!isMedium && !isExpanded) ? BottomNavBar(currentIndex: _currentIndex, onTap: _onTabChanged) : null,
                  ),
                  if (!isExpanded) AppSidebar(isOpen: _isSidebarOpen, currentTabIndex: _currentIndex, returnFocusNode: _menuButtonFocusNode, onClose: () => setState(() => _isSidebarOpen = false), onNavigateToTab: _onTabChanged),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
