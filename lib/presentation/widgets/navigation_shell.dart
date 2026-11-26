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
import 'navigation_tabs.dart';
import 'registration/open_registration_onboarding.dart';
import 'sidebar/app_docked_sidebar.dart';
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
    if (index == _registrationTabIndex) {
      openRegistrationOnboarding(context);
      return;
    }
    setState(() => _currentIndex = index);
    if (index == _volunteeringTabIndex) {
      sl<VolunteeringConfigProvider>().ensureLoaded();
    }
  }

  Widget _buildTabStack(List<Widget> tabs) => Stack(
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
  );

  @override
  Widget build(BuildContext context) {
    final isAuthenticated = context.watch<AuthProvider>().isAuthenticated;
    final tabs = buildNavigationTabs(isAuthenticated: isAuthenticated, onTabChanged: _onTabChanged);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final isExpanded = width >= LuminaFaithDesignSystem.expandedBreakpoint;
        final isMedium = !isExpanded && width >= LuminaFaithDesignSystem.compactBreakpoint;
        return ChangeNotifierProvider.value(
          value: sl<ChurchesProvider>(),
          child: Stack(
            children: [
              Scaffold(
                appBar: NavigationAppBar(menuFocusNode: _menuButtonFocusNode, showMenuButton: !isExpanded, onOpenMenu: () => setState(() => _isSidebarOpen = true)),
                body: Row(
                  children: [
                    if (isExpanded) AppDockedSidebar(currentTabIndex: _currentIndex, onNavigateToTab: _onTabChanged),
                    if (isMedium) AdaptiveNavigationRail(currentIndex: _currentIndex, onTap: _onTabChanged),
                    Expanded(child: _buildTabStack(tabs)),
                  ],
                ),
                bottomNavigationBar: (!isMedium && !isExpanded) ? BottomNavBar(currentIndex: _currentIndex, onTap: _onTabChanged) : null,
              ),
              if (!isExpanded) AppSidebar(isOpen: _isSidebarOpen, currentTabIndex: _currentIndex, returnFocusNode: _menuButtonFocusNode, onClose: () => setState(() => _isSidebarOpen = false), onNavigateToTab: _onTabChanged),
            ],
          ),
        );
      },
    );
  }
}
