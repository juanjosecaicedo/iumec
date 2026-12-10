import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_sidebar_theme.dart';
import '../navigation_tab_indices.dart';
import 'app_sidebar_content.dart';
import 'app_sidebar_item_config.dart';

/// Permanent docked left sidebar shown on expanded screens (width >= 840px).
class AppDockedSidebar extends StatelessWidget {
  final int currentTabIndex;
  final ValueChanged<int> onNavigateToTab;

  const AppDockedSidebar({
    super.key,
    required this.currentTabIndex,
    required this.onNavigateToTab,
  });

  void _handleSelectItem(AppSidebarItemConfig item) =>
      onNavigateToTab(item.tabIndex);

  @override
  Widget build(BuildContext context) {
    final sidebarTheme = AppSidebarTheme.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: sidebarTheme.background,
        border: Border(right: BorderSide(color: sidebarTheme.divider)),
      ),
      child: SizedBox(
        width: 272,
        height: double.infinity,
        child: SafeArea(
          right: false,
          child: AppSidebarContent(
            currentTabIndex: currentTabIndex,
            showHomeItem: true,
            onSelectItem: _handleSelectItem,
            onOpenSettings: () => onNavigateToTab(NavigationTabIndex.settings),
          ),
        ),
      ),
    );
  }
}
