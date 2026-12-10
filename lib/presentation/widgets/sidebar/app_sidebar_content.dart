import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_sidebar_theme.dart';
import '../../providers/volunteering_config_provider.dart';
import '../navigation_tab_indices.dart';
import 'app_sidebar_header.dart';
import 'app_sidebar_item_config.dart';
import 'app_sidebar_item_tile.dart';
import 'app_sidebar_items.dart';

/// Inner scrollable layout of [AppSidebar]: header, quick actions, settings,
/// and app version footer.
class AppSidebarContent extends StatelessWidget {
  final int currentTabIndex;
  final VoidCallback? onClose;
  final ValueChanged<AppSidebarItemConfig> onSelectItem;
  final VoidCallback onOpenSettings;
  final bool showHomeItem;

  const AppSidebarContent({
    super.key,
    required this.currentTabIndex,
    this.onClose,
    required this.onSelectItem,
    required this.onOpenSettings,
    this.showHomeItem = false,
  });

  @override
  Widget build(BuildContext context) {
    final sidebarTheme = AppSidebarTheme.of(context);
    final brightness = Theme.of(context).brightness;
    final strings = AppStrings.of(context);
    final volunteeringEnabled =
        context.watch<VolunteeringConfigProvider>().config?.enabled ?? false;
    final items = buildQuickActionSidebarItems(volunteeringEnabled: volunteeringEnabled);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSidebarHeader(onClose: onClose),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: 10),
            children: [
              if (showHomeItem)
                AppSidebarItemTile(
                  label: context.tr('Inicio'),
                  icon: Icons.home_outlined,
                  iconColor: sidebarTheme.textPrimary,
                  isActive: currentTabIndex == 0,
                  onTap: () => onSelectItem(
                    AppSidebarItemConfig(id: 'home', labelKey: 'Inicio', icon: Icons.home_outlined, color: sidebarTheme.textPrimary, tabIndex: 0),
                  ),
                ),
              for (final item in items)
                AppSidebarItemTile(
                  label: context.tr(item.labelKey),
                  icon: item.icon,
                  iconColor: item.resolveIconColor(brightness),
                  isActive: item.tabIndex == currentTabIndex,
                  onTap: () => onSelectItem(item),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Divider(height: 1, color: sidebarTheme.divider),
              ),
              AppSidebarItemTile(
                label: strings.settingsTitle,
                icon: Icons.settings_outlined,
                iconColor: sidebarTheme.textSecondary,
                isActive: currentTabIndex == NavigationTabIndex.settings,
                onTap: onOpenSettings,
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Text(
            '${AppConstants.appName} • ${context.tr('Versión')} ${AppConstants.appVersion}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: sidebarTheme.textSecondary.withValues(alpha: 0.75),
              fontSize: 11,
            ),
          ),
        ),
      ],
    );
  }
}
